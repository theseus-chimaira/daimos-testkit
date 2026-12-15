#!/bin/sh
# Same production implementation on host, GCC and KCC native PDP-6.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/volume-id-test.XXXXXXXX")
echo "Volume ID evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libc"
python3 "$base/volume-id-vectors.py" "$w/volume-id-vectors.h"
${HOST_CC:-cc} -std=c89 -pedantic -Wall -Wextra -Werror -O2 -I"$w" -I"$lib" "$base/volume-id.c" "$lib/volume_id.c" "$lib/volume_id_time.c" "$lib/volume_id_text.c" -o "$w/host"
"$w/host"
echo 'host PASS'
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then
        cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
        flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
    else
        cc=kcc
        flags='-Pgnu99 -O -x=pdp6 -m=gas'
    fi
    for s in "$base/volume-id.c" "$lib/volume_id.c" "$lib/volume_id_time.c" "$lib/volume_id_text.c"; do
        "$cc" $flags -I"$w" -I"$lib" -S "$s" -o "$w/$compiler-$(basename "$s" .c).s"
    done
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$compiler-$emu" --name volume_id --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$compiler-"*.s > "$w/$compiler-$emu.log" 2>&1 || { tail -35 "$w/$compiler-$emu.log"; exit 1; }
        echo "$compiler $emu PASS"
    done
done
