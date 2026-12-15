#!/bin/sh
# Current boot C plus native MM leaves, no physical guest claim.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-mm-boot.XXXXXXXX")
echo "MM boot evidence: $work"
kernel="$DAIMOS_REPO/system/kernel"
inc="-I$kernel/mm -I$kernel/proc -I$kernel/core -I$kernel/fs -I$kernel/drivers -I$kernel/modules -I$kernel/storage -I$PDP10_PREFIX/include"

# Extract the original slot-count policy, without linking unrelated boot I/O.
python3 - "$kernel" "$work" <<'PYMM'
from pathlib import Path
import sys
kernel, work = map(Path, sys.argv[1:])
src = (kernel / 'proc/proc_boot.c').read_text()
a = src.index('unsigned int\nproc_slots_for_core(')
b = src.index('\n}', a) + 2
(work / 'slots.c').write_text('#include "proc.h"\n' + src[a:b] + '\n')
src = (kernel / 'mm/mm_pdp6.s').read_text()
def leaf(a, b):
    start = src.index(a)
    return src[start:src.index(b, start)]
parts = ['.text', '\n'.join(x for x in src.splitlines() if x.strip().startswith('.equ ')),
         '\n'.join('.globl ' + x for x in ('mm_alloc', 'mm_alloc_aligned', 'mm_alloc_aligned_noreclaim', 'mm_pin', 'mm_unpin', 'mm_free', 'mm_compact')),
         leaf('mm_delete:\n', '; Move one process extent'),
         leaf('mm_compact:\n', '; int mm_alloc_aligned(words'),
         leaf('mm_arena_fits:\n', '; int mm_free(base'),
         leaf('mm_free:\n', '\n        .bss\n')]
(work / 'mm.s').write_text('\n'.join(parts))
PYMM
# The original boot cases have no movable process and no reclaimable
# provider. Keep pressure callbacks explicit; relocation is unexpected.
cat > "$work/callbacks.s" <<'ASM'
        .text
        .globl fs_memory_reclaim
        .globl proc_swap_reclaim
fs_memory_reclaim:
proc_swap_reclaim:
        seto 1,
        popj 17,
        .globl mm_move_extent
mm_move_extent:
        halt .
        .data
        .globl proc_current_slot
proc_current_slot: .word 0
        .bss
        .globl __test_exit
__test_exit: .block 1
ASM
for source in "$self/daimos-mm-boot.c" "$kernel/mm/mm_boot.c" "$work/slots.c"; do
    name=$(basename "$source" .c)
    "$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $inc \
        -S "$source" -o "$work/$name.s" > "$work/$name.log" 2>&1 || {
        cat "$work/$name.log" >&2; exit 1;
    }
done
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode go \
    --start 1000 --timeout 30 --workdir "$work/run" --name mm-boot \
    --expect __test_exit=0 "$self/daimos-test-crt0.s" \
    "$work/daimos-mm-boot.s" "$work/mm_boot.s" "$work/slots.s" \
    "$work/mm.s" "$work/callbacks.s" "$kernel/core/ret.s"
echo 'PASS original boot arena, reservation, descriptor and pin assertions'
