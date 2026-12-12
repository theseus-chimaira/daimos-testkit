#!/bin/sh
# V2214: rematerialized frame coordinates must remain legal MEM addresses.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/gcc-frame-address-reload-v1.XXXXXX")
echo "Evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cc=${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
sha256sum "$("$cc" -print-prog-name=cc1)"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for opt in O0 O1 O2 Os; do
    "$cc" -std=gnu99 -"$opt" -march=pdp6 -mcpu=pdp6 -S \
        "$base/pressure-v1.c" -o "$w/pressure-$opt.s"
    "$cc" -std=gnu99 -"$opt" -march=pdp6 -mcpu=pdp6 -S \
        "$base/witness-v1.c" -o "$w/witness-$opt.s"
    for emu in simh aap; do
        mode=step
        [ "$emu" != simh ] || mode=go
        p10run --machine pdp6 --emulator "$emu" --mode deposit \
            --exec-mode "$mode" --step-limit 1000000 --timeout 30 \
            --workdir "$w/$opt-$emu" --name frame_address_v2214 \
            --expect __test_exit=0 "$base/../daimos-test-crt0-v1.s" \
            "$w/exit.s" "$w/pressure-$opt.s" "$w/witness-$opt.s" \
            > "$w/$opt-$emu.log" 2>&1 || { cat "$w/$opt-$emu.log"; exit 1; }
        echo "PASS $opt $emu"
    done
done
