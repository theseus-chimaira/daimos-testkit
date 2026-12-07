#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/libc-s6-uint-tests-v74.XXXXXX")
echo "SIXBIT integer evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libc"
incs="-I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$d"
done
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then
        cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
    else
        cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'
    fi
    for emu in simh aap; do
        mode=go; extra=
        if [ "$emu" = aap ]; then mode=step; extra=-DS6_UINT_CURATED; fi
        "$cc" $flags $incs $extra -S "$base/daimos-libc-s6-uint-20261207-v74.c" -o "$w/test-$compiler-$emu.s"
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 150000000 --timeout 120 --workdir "$w/$compiler-$emu" --name libc_s6_uint_v74 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/test-$compiler-$emu.s" "$lib/s6_uint-v1.s" > "$w/$compiler-$emu.log" 2>&1 || { tail -30 "$w/$compiler-$emu.log"; exit 1; }
        echo "$compiler $emu PASS"
    done
done
