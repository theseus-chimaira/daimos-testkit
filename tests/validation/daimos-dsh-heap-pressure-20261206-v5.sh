#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-heap-pressure-v5.XXXXXX")
echo "Heap pressure evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$work/exit.s"
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    set --
    for inc in $incs; do set -- "$@" --gcc-extra "$inc"; done
    p10run --machine pdp6 --emulator "$emu" --mode deposit \
        --exec-mode "$mode" --step-limit 1000000 --timeout 60 \
        --workdir "$work/$emu" --name dsh_heap_pressure_v5 \
        --gcc-extra -Os --expect __test_exit=0 "$@" \
        "$base/daimos-test-crt0-v1.s" "$work/exit.s" \
        "$base/daimos-dsh-heap-pressure-20261206-v5.c" \
        "$DAIMOS_REPO/userland/dsh/dsh_heap.c" \
        > "$work/$emu.log" 2>&1 || { tail -45 "$work/$emu.log"; exit 1; }
    echo "DSH heap pressure GCC $emu: PASS"
done
