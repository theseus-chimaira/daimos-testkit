#!/bin/sh
# V243 occupancy model, extended to the two disjoint memory ranges.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")" && pwd)}
w=$(mktemp -d "$TMPDIR/dsh-reserve-model-v276.XXXXXX")
echo "V276 model evidence: $w"
python3 "$base/daimos-dsh-reserve-model-20261210-v276.py" "${DSH_MODEL_ORACLE:-$base/daimos-dsh-heap-placement-test-20261210-v243.c}" "$w/test.c"
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -DHEADER_WORDS=1 -S "$w/test.c" -o "$w/test.s"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/simh" --name heap_reserve_v276 --expect __test_exit=0 --examine heap_peak_words_v276 --examine heap_refusals_v276 "${DSH_VALIDATION_DIR:-$base/../validation}/daimos-test-crt0-v1.s" "$w/exit.s" "$w/test.s" > "$w/simh.log" 2>&1 || { tail -30 "$w/simh.log"; exit 1; }
echo 'V276 two-pool occupancy model PASS'; tail -15 "$w/simh.log"
