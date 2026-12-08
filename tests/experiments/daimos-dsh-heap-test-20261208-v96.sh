#!/bin/sh
# Test actual old/new allocators on native word addresses, including
# pressure, growth, coalescing, trim, refused shrink and failed growth.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-heap-test-v96.XXXXXX")
echo "Heap V96 evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for v in old new; do
        src="$base/daimos-dsh-heap-control-20261208-v96.c"
        [ "$v" != new ] || src="$base/daimos-dsh-heap-20261208-v96.c"
        "$c" $flags $incs -S "$src" -o "$w/$cc-$v-heap.s"
    done
    for case in heap-grow-20261207-v19 heap-trim-20261207-v22 heap-pressure-20261206-v5; do
        "$c" $flags $incs -S "$base/../validation/daimos-dsh-$case.c" -o "$w/$cc-$case.s"
        for v in old new; do
            for emu in simh aap; do
                mode=go; [ "$emu" != aap ] || mode=step
                name=heap_v96
                dir="$w/$cc-$case-$v-$emu"
                p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 1000000 --timeout 120 --workdir "$dir" --name "$name" --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/exit.s" "$w/$cc-$case.s" "$w/$cc-$v-heap.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
                echo "$cc $case $v $emu PASS"
                if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/$name.report.txt"; fi
            done
        done
    done
done
