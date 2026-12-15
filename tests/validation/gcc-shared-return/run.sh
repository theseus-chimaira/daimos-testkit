#!/bin/sh
# Validate successful checks, individual error edges and side-effect order.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/gcc-shared-return-test.XXXXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cc=${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
printf 'Evidence: %s\n' "$w"
sha256sum "$("$cc" -print-prog-name=cc1)"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for bits in 71 72; do
    for arch in base pdp6; do
        cell=$bits-$arch
        "$cc" -std=c99 -Os -march="$arch" -mlong-long-${bits}bit \
            -fno-builtin -fno-common -ffreestanding -S "$base/witness.c" \
            -o "$w/$cell.s"
        for emu in simh aap; do
            mode=step
            [ "$emu" != simh ] || mode=go
            log="$w/$cell-$emu.log"
            p10run --machine pdp6 --gcc-extra "-mlong-long-${bits}bit" --emulator "$emu" --mode deposit \
                --exec-mode "$mode" --step-limit 1000000 --timeout 30 \
                --workdir "$w/$cell-$emu" --name shared_return \
                --expect __test_exit=0 "$base/../daimos-test-crt0.s" \
                "$w/exit.s" "$w/$cell.s" > "$log" 2>&1 || { cat "$log"; exit 1; }
            printf 'PASS %s %s\n' "$cell" "$emu"
        done
    done
done
