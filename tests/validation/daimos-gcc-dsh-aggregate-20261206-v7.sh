#!/bin/sh
# Regression: indexed native aggregate member copy, original v6 reproducer.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-gcc-aggregate-v7.XXXXXX")
echo "GCC aggregate evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cc=${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
sha256sum "$cc" "$("$cc" -print-prog-name=cc1)"
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -S \
    "$base/daimos-gcc-dsh-aggregate-20261206-v7.c" -o "$work/probe.s"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$work/exit.s"
rc=0
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    if p10run --machine pdp6 --emulator "$emu" --mode deposit \
        --exec-mode "$mode" --step-limit 1000000 --timeout 30 \
        --workdir "$work/$emu" --name dsh_aggregate_v7 \
        --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" \
        "$work/exit.s" "$work/probe.s" > "$work/$emu.log" 2>&1; then
        echo "GCC aggregate $emu: PASS"
    else
        cat "$work/$emu.log"
        rc=1
    fi
done
exit "$rc"
