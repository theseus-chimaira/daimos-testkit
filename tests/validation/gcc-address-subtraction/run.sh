#!/bin/sh
# Exercise the constant-folder regression with the existing p10run harness.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/gcc-address-subtraction.XXXXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cc=${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
printf 'Evidence: %s\n' "$w"
sha256sum "$("$cc" -print-prog-name=cc1)"
for bits in 71 72; do
    for opt in O0 O1 O2 Os; do
        for test in reserve arithmetic; do
            for cpu in pdp6 ka10; do
                cell=$bits-$opt-$test-$cpu
                "$cc" -std=gnu99 -"$opt" -march="$cpu" -mcpu="$cpu" \
                    -mlong-long-${bits}bit -S "$base/$test.c" -o "$w/$cell.s"
                for emu in simh aap; do
                    [ "$cpu:$emu" != ka10:aap ] || continue
                    mode=go
                    [ "$emu" != aap ] || mode=step
                    log="$w/$cell-$emu.log"
                    p10run --machine "$cpu" --gcc-extra "-mlong-long-${bits}bit" \
                        --emulator "$emu" --mode deposit --exec-mode "$mode" \
                        --step-limit 1000000 --timeout 30 --workdir "$w/$cell-$emu" \
                        --name address_subtraction --expect __test_exit=0 \
                        --examine observed "$base/../daimos-test-crt0.s" \
                        "$w/$cell.s" >"$log" 2>&1 || { cat "$log"; exit 1; }
                    printf 'PASS %s %s\n' "$cell" "$emu"
                done
            done
        done
    done
done
