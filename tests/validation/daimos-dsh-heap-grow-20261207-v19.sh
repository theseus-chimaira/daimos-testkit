#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-heap-grow-native-v19.XXXXXX")
echo "Heap growth evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-heap-grow-20261207-v19.c" -o "$w/probe.s"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$DAIMOS_REPO/userland/dsh/dsh_heap.c" -o "$w/heap.s"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 1000000 --timeout 60 --workdir "$w/$emu" --name dsh_heap_grow_v19 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/exit.s" "$w/probe.s" "$w/heap.s" > "$w/$emu.log" 2>&1 || { tail -45 "$w/$emu.log"; exit 1; }
    echo "DSH heap growth GCC $emu: PASS"
done
