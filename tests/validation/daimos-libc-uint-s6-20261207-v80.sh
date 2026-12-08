#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/libc-uint-s6-v80.XXXXXX")
echo "Decimal format evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -S "$base/daimos-libc-uint-s6-20261207-v80.c" -o "$w/$compiler.s"
    for emu in simh aap; do
        mode=step; [ "$emu" != simh ] || mode=go
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$compiler-$emu" --name uint_s6_v80 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/$compiler.s" "$DAIMOS_REPO/userland/libc/uint-s6-v1.s" "$base/../experiments/daimos-dsh-put-uint-20261207-v80.s" > "$w/$compiler-$emu.log" 2>&1 || { tail -30 "$w/$compiler-$emu.log"; exit 1; }
        echo "$compiler $emu PASS"
    done
done
