#!/bin/sh
# Reuse V221's native occupancy model and existing p10run symbol inspection.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${1:?placement}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation=${DSH_VALIDATION_DIR:-$base/../validation}
w=$(mktemp -d "$TMPDIR/dsh-heap-placement-test-v243.XXXXXX")
echo "V243 model evidence: $w"
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
case "$1" in base) defs='';; upper) defs='-DUPPER_SPLIT_V243';; best) defs='-DBEST_FIT_V243';; bestupper) defs='-DBEST_FIT_V243 -DUPPER_SPLIT_V243';; tail) defs='-DTAIL_REUSE_V243';; *) exit 2;; esac
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
"$cc" $flags $incs -DHEADER_WORDS=1 $defs -S "$base/daimos-dsh-heap-placement-test-20261210-v243.c" -o "$w/test.s"
"$cc" $flags $incs -S "$DAIMOS_REPO/userland/dsh/dsh_heap.c" -o "$w/heap.s"
for emu in ${DSH_TEST_EMULATORS:-simh}; do
 mode=go; [ "$emu" != aap ] || mode=step
 p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$emu" --name heap_v243 --expect __test_exit=0 --examine heap_peak_words_v243 --examine heap_refusals_v243 "$validation/daimos-test-crt0-v1.s" "$w/exit.s" "$w/test.s" "$w/heap.s" > "$w/$emu.log" 2>&1 || { tail -30 "$w/$emu.log"; exit 1; }
 echo "$1 $emu PASS"; cat "$w/$emu.log" | tail -15
 grep -Ei 'heap_peak_words_v243|heap_refusals_v243' "$w/$emu/heap_v243.report.txt" || true
done
