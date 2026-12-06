#!/bin/sh
# Dirty padding, word boundaries and invalid requests on host and PDP-6.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/edcore-padding-v3.XXXXXX")
echo "EDCORE padding diagnostics: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src="$DAIMOS_REPO/userland/edcore"
core="$DAIMOS_REPO/system/kernel/core"
testsrc="$base/daimos-edcore-padding-20261206-v3.c"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$src" -I"$core" \
    "$testsrc" "$src/edcore_s6.c" "$src/edcore_a7.c" -o "$work/host"
"$work/host"
echo 'EDCORE dirty padding host: PASS'
(
    cd "$work"
    TERM=dumb kcc -S -v=nostats -Pgnu99 -O -x=pdp6 -m=gas \
        -I"$src" -I"$core" -R=test-v3 "$testsrc"
    for format in s6 a7; do
        TERM=dumb kcc -S -v=nostats -Pgnu99 -O -x=pdp6 -m=gas \
            -I"$src" -I"$core" -R="$format-v3" "$src/edcore_$format.c"
    done
)
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$work/exit.s"
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    p10run --machine pdp6 --emulator "$emu" --mode deposit \
        --exec-mode "$mode" --step-limit 1000000 --timeout 60 \
        --workdir "$work/kcc-$emu" --name edcore_padding_kcc_v3 \
        --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" \
        "$work/exit.s" "$work/test-v3.s" "$work/s6-v3.s" "$work/a7-v3.s" \
        > "$work/kcc-$emu.log" 2>&1 || { tail -45 "$work/kcc-$emu.log"; exit 1; }
    echo "EDCORE dirty padding KCC $emu: PASS"
    p10run --machine pdp6 --emulator "$emu" --mode deposit \
        --exec-mode "$mode" --step-limit 1000000 --timeout 60 \
        --workdir "$work/gcc-$emu" --name edcore_padding_gcc_v3 \
        --gcc-extra -Os --gcc-extra "-I$src" --gcc-extra "-I$core" \
        --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" \
        "$work/exit.s" "$testsrc" "$src/edcore_s6.c" "$src/edcore_a7.c" \
        > "$work/gcc-$emu.log" 2>&1 || { tail -45 "$work/gcc-$emu.log"; exit 1; }
    echo "EDCORE dirty padding GCC $emu: PASS"
done
