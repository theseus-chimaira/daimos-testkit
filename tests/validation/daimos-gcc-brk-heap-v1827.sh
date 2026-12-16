#!/bin/sh
# Verify GCC-built DAIMOS libc heap and real BRK in a PDP-6 guest.
# No compiler test-only I/O stubs or KCC varargs entry are linked.
set -eu
: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-gcc-brk-heap-v1827.XXXXXXXX")
passed=0
trap 'if [ "$passed" = 1 ] && [ "${KEEP_WORK:-0}" != 1 ]; then rm -rf "$work"; else echo "GCC BRK heap guest diagnostics: $work" >&2; fi' EXIT HUP INT TERM
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
build="$work/build"
obj="$work/obj"
libc_build="$work/libc-build"
pty="$work/pty-run"
probes="$work/probes.txt"
dcs_port=$((23000 + ($$ % 7000)))
ge_port=$((43000 + ($$ % 7000)))
mkdir -p "$obj"
export PATH="$PDP10_PREFIX/bin:$PATH"
gcc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
das="$PDP10_PREFIX/bin/das"
dlink="$PDP10_PREFIX/bin/dlink"
stdio=${P10_STDIO_LIBDIR:-"$PDP10_PREFIX/lib/gcc-lib/pdp10-dec-none/3.2/freestanding"}
stdio_include=${P10_STDIO_INCLUDEDIR:-"$PDP10_PREFIX/pdp10-dec-none/include"}
libgcc=$("$gcc" -print-libgcc-file-name)

for file in "$stdio/libp10stdio-integer.a" \
            "$stdio/libp10stdio-daimos.a" \
            "$stdio_include/p10stdio-daimos.h" \
            "$libgcc"; do
    test -f "$file" || { echo "missing real GCC stdio: $file" >&2; exit 2; }
done

make -C "$DAIMOS_REPO/userland/libc" build \
    CC="$PDP10_PREFIX/bin/kcc" BUILD_ROOT="$libc_build" \
    PDP10_PREFIX="$PDP10_PREFIX" >"$work/libc-build.log" 2>&1 || {
    tail -45 "$work/libc-build.log" >&2
    exit 1
}

"$gcc" -std=c89 -ffreestanding -fno-builtin -march=pdp6 \
    -O0 -I "$stdio_include" \
    -S "$base/daimos-gcc-brk-heap-v1827.c" \
    -o "$obj/brk-heap-v1827.s"
for file in crt0 syscall; do
    "$das" -F -C -O "$obj/$file.dobj" \
        "$DAIMOS_REPO/userland/libc/$file.s"
done
"$das" -F -C -O "$obj/brk-heap-v1827.dobj" \
    "$obj/brk-heap-v1827.s"
"$gcc" -std=c89 -ffreestanding -fno-builtin -march=pdp6 \
    -Os -S "$DAIMOS_REPO/userland/libc/stdlib.c" \
    -I "$DAIMOS_REPO/userland/libc" \
    -I "$DAIMOS_REPO/system/kernel/core" \
    -I "$DAIMOS_REPO/system/kernel/fs" \
    -I "$DAIMOS_REPO/system/kernel/proc" \
    -I "$DAIMOS_REPO/system/kernel/storage" \
    -I "$PDP10_PREFIX/lib/kcc/include" -I "$PDP10_PREFIX/include" \
    -o "$obj/stdlib-v1827.s"
"$das" -F -C -O "$obj/stdlib-v1827.dobj" "$obj/stdlib-v1827.s"
"$dlink" --daimos-uuo-relax -b 020 \
    -o "$obj/gcc-brk-heap-v1827.dxr" \
    -M "$obj/gcc-brk-heap-v1827.map" \
    "$obj/crt0.dobj" "$obj/brk-heap-v1827.dobj" \
    "$obj/stdlib-v1827.dobj" "$libc_build/libc/memset.dobj" \
    "$libc_build/libc/memcpy.dobj" \
    "$stdio/libp10stdio-daimos.a" \
    "$stdio/libp10stdio-integer.a" "$obj/syscall.dobj" "$libgcc"
for symbol in malloc free calloc realloc dsys_brk; do
    grep -q "^$symbol[[:space:]]" "$obj/gcc-brk-heap-v1827.map" || {
        echo "GCC BRK heap did not link real $symbol" >&2
        exit 1
    }
done

"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -o "$pty" \
    "$base/../../tools/pty-run.c"
cat >"$probes" <<'EOF_PROBES'
probe daimos-gcc-brk-heap-v1827
command /CONFIG/GCCHEAP; ECHO STATUS:$?
contains GCC-HEAP-V1827-PASS
contains STATUS:0
end
EOF_PROBES

make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build/system/boot/pdp6" PDP10_PREFIX="$PDP10_PREFIX" \
    DAS_REPO="${DAS_REPO:-$DAIMOS_REPO/../das}" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" \
    KCC_REPO="${KCC_REPO:-$DAIMOS_REPO/../kcc}" \
    SIMH_CPU_KWORDS="${SIMH_CPU_KWORDS:-256}" \
    SIMH_DCS0_PORT="$dcs_port" SIMH_GE0_PORT="$ge_port" \
    D6FS_EXTRA_ARGS="-f /CONFIG/GCCHEAP:$obj/gcc-brk-heap-v1827.dxr:555:dxr" \
    >"$work/guest-build.log" 2>&1 || {
    tail -55 "$work/guest-build.log" >&2
    exit 1
}

"$base/../../tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" \
    --dofile "$build/system/boot/pdp6/boot.ini" \
    --pty-run "$pty" --login ROOT --probes "$probes" \
    --work-dir "$work/run" --markdown-report "$work/report.md"
passed=1
echo "PASS: GCC DAIMOS BRK-backed heap v1827"
