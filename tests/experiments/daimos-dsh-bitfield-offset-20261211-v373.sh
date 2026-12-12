#!/bin/sh
# Reuse the native p10run/CRT exit oracle on both PDP-6 simulators.
set -eu
: "${PDP10_PREFIX:?}" "${GCC_CANDIDATE:?set candidate compiler driver}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
GCC_CONTROL=${GCC_CONTROL:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
w=$(mktemp -d "$TMPDIR/dsh-field-offset-regression-v373.XXXXXX")
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for mode in O0 O1 O2 Os; do
    for kind in control candidate; do
        case "$kind" in control) gcc=$GCC_CONTROL;; candidate) gcc=$GCC_CANDIDATE;; esac
        "$gcc" -std=gnu99 -"$mode" -march=pdp6 -mcpu=pdp6 -S \
            "$here/daimos-dsh-bitfield-offset-20261211-v373.c" \
            -o "$w/$kind-$mode.s"
        for emu in simh aap; do
            log="$w/$kind-$mode-$emu.log"
            if p10run --machine pdp6 --emulator "$emu" --mode deposit \
                --exec-mode step --step-limit 2000000 --timeout 60 \
                --workdir "$w/$kind-$mode-$emu" --name field_offset_v373 \
                --expect __test_exit=0 \
                "$here/../validation/daimos-test-crt0-v1.s" "$w/exit.s" \
                "$w/$kind-$mode.s" > "$log" 2>&1; then
                test "$kind" = candidate || { echo "Unexpected control PASS: $log"; exit 1; }
            else
                test "$kind" = control || { cat "$log"; exit 1; }
                # Reject infrastructure failures: control must actually exit 1.
                grep -q '^FAIL: __test_exit: got 000000000001 expected 000000000000' "$log"
            fi
            printf '%s %s %s expected result\n' "$kind" "$mode" "$emu"
        done
    done
done
printf 'PASS V373: eight native control failures and eight corrected passes; evidence %s\n' "$w"
