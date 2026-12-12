#!/bin/sh
# Reuse V276's occupancy model with the V243 lower-split placement rule.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_HEAP_SOURCE_DIR:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")" && pwd)}
validation=${DSH_VALIDATION_DIR:-$base/../validation}
w=$(mktemp -d "$TMPDIR/dsh-reserve-lower-model-v317.XXXXXX")
echo "V317 model evidence: $w"
python3 "$base/daimos-dsh-reserve-model-20261210-v276.py" \
    "$base/daimos-dsh-heap-placement-test-20261210-v243.c" "$w/test.c"
python3 - "$w/test.c" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1])
s=p.read_text()
# V243's lower-split placement and the corresponding V276 anchor.
for old,new in (
    ('occupy(slot,stop-need,need);','occupy(slot,at,need);'),
    ('if(anchor!=dsh_heap_reserve_v276+129U)return 23;',
     'if(anchor!=dsh_heap_reserve_v276+1U)return 23;'),
    ('for(i=128;i<R;++i)occupied[i]=SLOTS+1U;',
     'for(i=0;i<R-128;++i)occupied[i]=SLOTS+1U;')):
    assert s.count(old)==1,old
    s=s.replace(old,new,1)
p.write_text(s)
PY
incs="-I$DSH_HEAP_SOURCE_DIR -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs \
    -DHEADER_WORDS=1 -S "$w/test.c" -o "$w/test.s"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for emu in simh aap; do
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step \
        --step-limit 15000000 --timeout 120 --workdir "$w/$emu" \
        --name heap_v317 --expect __test_exit=0 \
        --examine heap_peak_words_v276 --examine heap_refusals_v276 \
        "$validation/daimos-test-crt0-v1.s" "$w/exit.s" \
        "$DSH_HEAP_SOURCE_DIR/dsh_heap_reserve_v306.s" "$w/test.s" \
        > "$w/$emu.log" 2>&1 || { tail -30 "$w/$emu.log"; exit 1; }
    echo "V276 lower placement $emu PASS"
done
