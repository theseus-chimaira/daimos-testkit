#!/bin/sh
# Exact bounded arithmetic with the existing PDP-6 native test harness.
set -eu
: "${PDP10_PREFIX:?}" "${DSH_BOUNDED_HEADER_DIR:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
w=$(mktemp -d "$TMPDIR/dsh-bounded-s6-v334.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation=${DSH_VALIDATION_DIR:-$base/../validation}
src="$base/daimos-dsh-bounded-s6-20261211-v334.c"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for mode in gcc-Os gcc-O2 kcc; do
    case "$mode" in
      gcc-*) pdp10-dec-none-gcc -std=gnu99 -"${mode#gcc-}" -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_RUN_V202 -I"$DSH_BOUNDED_HEADER_DIR" -S "$src" -o "$w/test-$mode.s";;
      kcc) kcc -Pgnu99 -O -x=pdp6 -m=gas -DDSH_NATIVE_RUN_V202 -I"$DSH_BOUNDED_HEADER_DIR" -S "$src" -o "$w/test-$mode.s";;
    esac
    for emu in simh aap; do
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step \
            --step-limit 1000000 --timeout 40 --workdir "$w/$mode-$emu" \
            --name bounded_v334 --expect __test_exit=0 \
            "$validation/daimos-test-crt0-v1.s" "$w/exit.s" "$w/test-$mode.s" \
            > "$w/$mode-$emu.log" 2>&1 || { tail -30 "$w/$mode-$emu.log"; exit 1; }
        echo "$mode $emu 512 values PASS"
    done
done
echo "Evidence $w"
