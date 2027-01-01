#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/edcore-line.XXXXXX")
echo "EDCORE line evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src="$DAIMOS_REPO/userland/edcore"
incs="-I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror $incs \
    "$base/daimos-edcore-line.c" "$src/edcore_s6.c" \
    "$src/edcore_a7.c" "$src/edcore_line_s6.c" "$src/edcore_line_a7.c" \
    -o "$work/host"
"$work/host"
echo 'EDCORE line host: PASS'
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$work/exit.s"
# KCC and GCC must exercise the same reusable line and packed library.
(
    cd "$work"
    for unit in "$base/daimos-edcore-line.c" \
        "$src/edcore_a7.c" \
        "$src/edcore_line_s6.c" "$src/edcore_line_a7.c"; do
        name=$(basename "$unit" .c)
        TERM=dumb kcc -S -v=nostats -Pgnu99 -O -x=pdp6 -m=gas \
            $incs -I"$PDP10_PREFIX/lib/kcc/include" -R="$name" "$unit"
    done
)
for emu in simh aap; do
    p10run --machine pdp6 --emulator "$emu" --mode deposit \
        --exec-mode step --step-limit 1500000 --timeout 60 \
        --workdir "$work/kcc-$emu" --name "edcore_line_kcc_$emu" \
        --expect __test_exit=0 "$base/daimos-test-crt0.s" \
        "$work/exit.s" "$work/daimos-edcore-line.s" \
        "$src/edcore_s6.s" "$work/edcore_a7.s" \
        "$work/edcore_line_s6.s" "$work/edcore_line_a7.s" \
        "$DAIMOS_REPO/userland/libc/s6_digit.s" \
        > "$work/kcc-$emu.log" 2>&1 || { tail -45 "$work/kcc-$emu.log"; exit 1; }
    echo "EDCORE line KCC $emu: PASS"
done
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    set --
    for inc in $incs; do set -- "$@" --gcc-extra "$inc"; done
    p10run --machine pdp6 --emulator "$emu" --mode deposit \
        --exec-mode "$mode" --step-limit 1000000 --timeout 60 \
        --workdir "$work/$emu" --name edcore_line_gcc \
        --gcc-extra -std=gnu99 --gcc-extra -Os --expect __test_exit=0 "$@" \
        "$base/daimos-test-crt0.s" "$work/exit.s" \
        "$base/daimos-edcore-line.c" "$src/edcore_s6.s" \
        "$src/edcore_a7.c" "$src/edcore_line_s6.c" "$src/edcore_line_a7.c" \
        "$DAIMOS_REPO/userland/libc/s6_digit.s" \
        > "$work/$emu.log" 2>&1 || { tail -45 "$work/$emu.log"; exit 1; }
    echo "EDCORE line GCC $emu: PASS"
done
