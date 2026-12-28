#!/bin/bash
# build.sh [vm]: kernel, modules and device trees for the Comet. `vm` adds what the test in a virtual machine needs.
# Result in $WORK/out. Stops when the disk has less than 1500 MB left.
set -euo pipefail
. "$(dirname "$0")/env.sh"
D=$SRC/arch/arm64/boot/dts/rockchip
mkdir -p "$OUT"
for p in "$R"/patches/*.patch; do
    [ -e "$p" ] || continue
    grep -qxF "${p##*/}" "$SRC/.gluur-patches" 2>/dev/null || { patch -d "$SRC" -p1 <"$p"; echo "${p##*/}" >>"$SRC/.gluur-patches"; }
done
boards=()
for f in "$R"/dts/*; do
    cmp -s "$f" "$D/${f##*/}" || cp "$f" "$D/"
    case $f in *.dts) b=$(basename "$f" .dts).dtb; boards+=("rockchip/$b")
        grep -q "[[:space:]]$b" "$D/Makefile" || echo "dtb-\$(CONFIG_ARCH_ROCKCHIP) += $b" >>"$D/Makefile";; esac
done
c=("$R/config/comet.config"); [ "${1:-}" != vm ] || c+=("$R/config/vm.config")
cat "$SRC/arch/arm64/configs/rv1126b_defconfig" "${c[@]}" >"$OUT/.config"
"${KM[@]}" olddefconfig >"$WORK/config.log" 2>&1
# Every line of ours must have survived. One that is off may also be missing.
bad=0
while read -r l; do
    case $l in CONFIG*) grep -qxF -- "$l" "$OUT/.config" || { echo "NOT TAKEN: $l"; bad=1; } ;;
        "# CONFIG"*) n=${l#\# }; n=${n%% *}; ! grep -q "^$n=" "$OUT/.config" || { echo "STILL ON: $n"; bad=1; } ;; esac
done < <(cat "${c[@]}")
[ $bad = 0 ]
"${KM[@]}" -j"${JOBS:-6}" Image modules "${boards[@]}" >"$WORK/build.log" 2>&1 & b=$!
while kill -0 $b 2>/dev/null; do
    [ "$(df -Pm "$OUT" | awk 'END{print $4}')" -ge 1500 ] || { kill $b; echo "disk full" | tee -a "$WORK/build.log"; }
    sleep 3
done
wait $b || { grep -nE "rror|\*\*\*" "$WORK/build.log" | head -20; exit 1; }
cat "$OUT/include/config/kernel.release"
