#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/libc-s6-range-tests-v71.XXXXXX")
echo "SIXBIT range evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libc"
incs="-I$lib -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then
        cc="$DSH_GCC"; flags="-std=gnu99 -Os -march=pdp6 -mcpu=pdp6"
    else
        cc=kcc; flags="-Pgnu99 -O -x=pdp6 -m=gas"
    fi
    for emu in simh aap; do
        mode=go; extra=""
        if [ "$emu" = aap ]; then mode=step; extra=-DS6_RANGE_CURATED; fi
        "$cc" $flags $incs $extra -S "$base/daimos-libc-s6-range-20261207-v71.c" -o "$w/test-$compiler-$emu.s"
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 150000000 --timeout 120 --workdir "$w/$compiler-$emu" --name libc_s6_range_v71 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/test-$compiler-$emu.s" "$lib/s6_slice-v1.s" "$lib/s6_find-v1.s" > "$w/$compiler-$emu.log" 2>&1 || { tail -30 "$w/$compiler-$emu.log"; exit 1; }
        echo "SIXBIT range $compiler $emu PASS"
    done
done
# The real libc archive must extract no member for an unrelated caller.
make -s -j4 -C "$lib" CC=kcc BUILD_ROOT="$w/archive-build" build > "$w/archive-build.log" 2>&1
cat > "$w/nojoin-v71.s" <<'ASM'
        .text
        .globl _start
        .entry _start
_start:
        setz 1,
        popj 17,
ASM
das -F -C -O "$w/nojoin-v71.dobj" "$w/nojoin-v71.s"
dlink -b 020 -o "$w/nojoin-alone-v71.dxr" "$w/nojoin-v71.dobj"
dlink -b 020 -M "$w/nojoin-with-libc-v71.map" -o "$w/nojoin-with-libc-v71.dxr" "$w/nojoin-v71.dobj" "$w/archive-build/libc/libc.a"
cmp "$w/nojoin-alone-v71.dxr" "$w/nojoin-with-libc-v71.dxr"
if grep -Eq "u_s6_(slice|find)" "$w/nojoin-with-libc-v71.map"; then
    echo "Unexpected join symbol in unrelated caller" >&2
    exit 1
fi
echo "Unused libc archive: identical image PASS"
