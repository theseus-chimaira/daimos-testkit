#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/text-shared-read-v90.XXXXXX")
echo "Shared reader evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$c" $flags $incs -S "$base/daimos-text-shared-read-20261208-v90.c" -o "$w/$cc-test.s"
    "$c" $flags -DU_LIBC_PACKED_ONLY $incs -S "$DAIMOS_REPO/userland/libc/text.c" -o "$w/$cc-text.s"
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$cc-$emu" --name shared_read_v90 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/$cc-test.s" "$w/$cc-text.s" > "$w/$cc-$emu.log" 2>&1 || { tail -30 "$w/$cc-$emu.log"; exit 1; }
        echo "$cc $emu PASS"
    done
done
