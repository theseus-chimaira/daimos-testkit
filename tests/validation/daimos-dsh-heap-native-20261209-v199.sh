#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-heap-native-v199.XXXXXX")
echo "Production heap V199 evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
cc="$DSH_GCC"
flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
"$cc" $flags $incs -S "$DAIMOS_REPO/userland/dsh/dsh_heap.c" -o "$w/heap.s"
for test in layout boundary; do
    "$cc" $flags $incs -DHEADER_WORDS=1 -S "$base/../experiments/daimos-dsh-heap-$test-20261208-v97.c" -o "$w/$test.s"
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        dir="$w/$test-$emu"
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$dir" --name heap_v199 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/exit.s" "$w/$test.s" "$w/heap.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
        echo "production V199 $test $emu PASS"
        if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/heap_v199.report.txt"; fi
    done
done
