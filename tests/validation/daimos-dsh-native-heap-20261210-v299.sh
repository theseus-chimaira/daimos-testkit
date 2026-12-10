#!/bin/sh
# V299: reuse the independent V276 occupancy model for native heap.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-native-heap-v299.XXXXXX")
echo "V299 evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
d=$DAIMOS_REPO/userland/dsh
native=$d/dsh_heap_pdp6_v299.s
gcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
incs="-I$w -I$d -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
python3 "$base/../experiments/daimos-dsh-reserve-model-20261210-v276.py" "$base/../experiments/daimos-dsh-heap-placement-test-20261210-v243.c" "$w/model-c.c"
python3 - "$w" "$d/dsh_heap.c" "$native" <<'PY'
from pathlib import Path
import re,sys
w,ref,native=map(Path,sys.argv[1:]);s=native.read_text()
# Derive model reserve from the assembled source's storage declaration;
# independently match the lazy-init immediate before comparing layouts.
n=int(re.search(r'^dsh_heap_reserve_v276:\n\s*\.block\s+(\d+)',s,re.M)[1],8)
assert int(re.search(r'movei 6,(\d+)\n\s*movem 6,dsh_heap_reserve_v276',s)[1],8)==n
c=ref.read_text();c,k=re.subn(r'#define DSH_RESERVE_V276_WORDS \d+U',f'#define DSH_RESERVE_V276_WORDS {n}U',c);assert k==1
(w/'dsh_heap.c').write_text(c)
m=(w/'model-c.c').read_text();a='#include "dsh_heap.c"\n#define R DSH_RESERVE_V276_WORDS';assert m.count(a)==1
(w/'model-asm.c').write_text(m.replace(a,f'#include "dsh_heap.h"\n#define R {n}U\nextern kword_t dsh_heap_reserve_v276[R];'))
print('Matched reserve:',n)
PY
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for v in c asm; do
    "$gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -DHEADER_WORDS=1 -S "$w/model-$v.c" -o "$w/model-$v.s"
    # The model places reserve before the mock BRK arena. The independent
    # ASM object must precede the test object to retain that address order.
    if [ "$v" = asm ]; then set -- "$native" "$w/model-$v.s"; else set -- "$w/model-$v.s"; fi
    for emu in simh aap; do
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/$v-$emu" --name heap_v299 --expect __test_exit=0 --examine heap_peak_words_v276 --examine heap_refusals_v276 "$base/daimos-test-crt0-v1.s" "$w/exit.s" "$@" > "$w/$v-$emu.log" 2>&1 || { tail -30 "$w/$v-$emu.log"; exit 1; }
        echo "$v $emu V276 occupancy model PASS"
        grep '^P10RUN_STOP_V1' "$w/$v-$emu/heap_v299.report.txt" || :
    done
done
