# Linux for RV1126B KVM devices

> [!IMPORTANT]
> **This repository has moved.** The kernel is now in [gluur/gluur, in `soc/rv1126`](https://github.com/gluur/gluur/tree/main/soc/rv1126), with Linux 6.1. The history here stays readable.

This repository builds Rockchip's Linux 6.1 for the GL.iNet Comet PoE (GL-RM1PE), a KVM device with an RV1126B-P.

It is a part of Gluur, open source software to see and control a computer from a browser.

> [!WARNING]
> **This has never started on a real device**, only in a virtual machine. The Comet is in development. State: 2026-12-28.

| Folder | What |
|---|---|
| `dts/` | The device tree of the Comet PoE |
| `config/comet.config` | What we need beyond Rockchip's configuration for the chip |
| `config/vm.config` | Only for the test in a virtual machine |
| `scripts/` | Getting the source, the build and the test |
| `scripts/check-drivers.py` | Lists the parts in the device tree that no driver in the kernel names |
| `sources.conf` | The exact commit of Rockchip's kernel |

Mainline Linux has no device tree for this chip and no driver for its encoder. That is why this is Rockchip's kernel.

## Building

You need a PC with Linux, GCC for `aarch64-linux-gnu`, `flex`, `bison`, `bc`, Git and about 4 GB of space.

1. Set `WORK` to a build folder.
2. Run `scripts/get-source.sh`.
3. Run `scripts/build.sh`. The kernel, the modules and the device tree are then in `$WORK/out`.

`scripts/build.sh vm` builds a kernel that also starts in a virtual machine, and `scripts/vm.sh` starts it there.

## Before the first start on a device

- **Never start this kernel with GL.iNet's system.** That system asks the original driver for the version of the program in the HDMI chip. If the answer is missing, it writes that chip again and again. Others reported this.
- **Take the device tree into the resource part of the start file.** The boot loader reads it from there. Others reported this too.
- **Voltages** of the processor and the logic are those in GL.iNet's device tree. Nobody measured them with this kernel.
- **The HDMI chip** gets its power all the time, because Rockchip's driver does not switch it. Whether it is ready when the driver asks is open. Two other projects had to correct this driver.
- **The network chip** on the board is not known. The kernel has the drivers of Realtek and Motorcomm.
- The speed of the memory stays as the boot loader set it.
- `CONFIG_HWSPINLOCK_ROCKCHIP` must stay on. Without it the chip stops after about 25 seconds, by two reports.

## Licence

| Part | Licence |
|---|---|
| `config/` | GPL-2.0-only, in [`LICENSE`](LICENSE) |
| `dts/` | GPL-2.0-or-later or MIT, from the files of Rockchip and GL.iNet |
| `scripts/` and texts | BSD 3-Clause, in [`LICENSE-BSD`](LICENSE-BSD) |
