#!/bin/bash
# vm.sh <qemu-system-aarch64> <static busybox for arm64> [seconds]: starts the kernel, built with `build.sh vm`, in a virtual machine.
# That shows only that it starts and runs programs. The virtual machine has nothing of the real chip.
set -euo pipefail
. "$(dirname "$0")/env.sh"
QEMU=$1 BUSYBOX=$2
W=$(mktemp -d "$WORK/vm.XXXXXX"); trap 'rm -rf "$W"' EXIT
mkdir -p "$W/disk"/{bin,proc,sys,dev}; cp "$BUSYBOX" "$W/disk/bin/busybox"
cat >"$W/disk/init" <<'I'
#!/bin/busybox sh
/bin/busybox --install -s /bin; export PATH=/bin
mount -t proc proc /proc; mount -t sysfs sys /sys; mount -t devtmpfs dev /dev
uname -a; ls -l /dev/mpp_service /dev/dma_heap /dev/watchdog* 2>&1
sleep "$(sed 's/.*wait=//;s/ .*//' /proc/cmdline)"
grep -c . /proc/mounts; dmesg | grep -iE 'BUG|oops|panic|stall|lockup|Call trace' && echo "vm: TROUBLE" || echo "vm: PASS"
poweroff -f
I
chmod +x "$W/disk/init"
(cd "$W/disk" && find . | "${CPIO:-cpio}" -o -H newc 2>/dev/null | gzip -1) >"$W/disk.gz"
timeout 240 "$QEMU" ${QEMU_SHARE:+-L "$QEMU_SHARE"} -machine virt,gic-version=3 -cpu cortex-a53 -smp 4 -m 1024 -nographic -nic none -no-reboot \
    -kernel "$OUT/arch/arm64/boot/Image" -initrd "$W/disk.gz" -append "console=ttyAMA0 earlycon wait=${3:-10}" | tee "$WORK/vm.log"
grep -q 'vm: PASS' "$WORK/vm.log"
