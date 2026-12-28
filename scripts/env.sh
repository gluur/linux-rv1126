# Source this with WORK set, the build folder. CROSS: how the names of the compiler begin. TOOLS: a folder with flex, bison, bc and m4, if the
# system has none. CROSS_LIB: libraries for a compiler that is not installed.
R=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd); . "$R/sources.conf"
SRC=${WORK:?set WORK to the build folder}/src OUT=$WORK/out CROSS=${CROSS:-aarch64-linux-gnu-}
if [ -n "${TOOLS:-}" ]; then
    export PATH=$TOOLS/bin:$PATH BISON_PKGDATADIR=$TOOLS/share/bison M4=$TOOLS/bin/m4
    export LD_LIBRARY_PATH=$TOOLS/lib/x86_64-linux-gnu${CROSS_LIB:+:$CROSS_LIB}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
fi
KM=(nice make -C "$SRC" O="$OUT" ARCH=arm64 CROSS_COMPILE="$CROSS" PAHOLE=none RUSTC=none BINDGEN=none
    KBUILD_BUILD_USER=gluur KBUILD_BUILD_HOST=build KBUILD_BUILD_TIMESTAMP=2026-12-28)
[ -z "${TOOLS:-}" ] || KM+=(HOSTCFLAGS=-I"$TOOLS/include" HOSTLDFLAGS=-L"$TOOLS/lib/x86_64-linux-gnu")
