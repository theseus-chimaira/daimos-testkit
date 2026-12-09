#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-heap-upper-v107.XXXXXX")
echo "Heap upper V107 evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for v in 97 106; do
        h=1; src="$base/daimos-dsh-heap-20261208-v97.c"; [ "$v" != 106 ] || src="$base/daimos-dsh-heap-upper-20261208-v106.c"
        "$c" $flags $incs -DHEADER_WORDS=$h -S "$base/daimos-dsh-heap-boundary-20261208-v107.c" -o "$w/$cc-$v-test.s"
        "$c" $flags $incs -S "$src" -o "$w/$cc-$v-heap.s"
        for emu in simh aap; do
            mode=go; [ "$emu" != aap ] || mode=step
            dir="$w/$cc-$v-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$dir" --name heap_boundary_v97 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/exit.s" "$w/$cc-$v-test.s" "$w/$cc-$v-heap.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$cc V$v $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/heap_boundary_v97.report.txt"; fi
        done
    done
done
