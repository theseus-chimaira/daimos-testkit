#!/bin/sh
# Native aggregate member copy and six-word array stride regressions.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/gcc-aggregate.XXXXXX")
echo "GCC aggregate evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cc=${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
sha256sum "$cc" "$("$cc" -print-prog-name=cc1)"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$work/exit.s"
rc=0
# Keep the two distinct regression sources and both emulator checks.
for case in dsh-aggregate even-node-stride; do
    "$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -S \
        "$base/daimos-gcc-$case.c" -o "$work/$case.s"
    for emu in simh aap; do
        mode=step
        [ "$emu" != simh ] || mode=go
        if p10run --machine pdp6 --emulator "$emu" --mode deposit \
            --exec-mode "$mode" --step-limit 1000000 --timeout 30 \
            --workdir "$work/$case-$emu" --name "$case" \
            --expect __test_exit=0 "$base/daimos-test-crt0.s" \
            "$work/exit.s" "$work/$case.s" > "$work/$case-$emu.log" 2>&1; then
            echo "PASS: GCC $case $emu"
        else
            cat "$work/$case-$emu.log"
            rc=1
        fi
    done
done
exit "$rc"
