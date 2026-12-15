#!/bin/sh
# Native PDP-6 compaction -> MM move -> real VM, FS copy and runqueue.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-mm-compaction.XXXXXX")
echo "Compaction evidence: $work"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
# Extract the original shared leaves once, including current runqueue
# constants and the common return library. Sleep/timer paths are linked
# but not exercised by these three relocation fixtures.
python3 - "$DAIMOS_REPO/system/kernel" "$work/production.s" <<'PYMM'
from pathlib import Path
import sys
root, target = map(Path, sys.argv[1:])
mm = (root / 'mm/mm_pdp6.s').read_text()
proc = (root / 'proc/proc_pdp6.s').read_text()
vm = (root / 'proc/vm_pdp6.s').read_text()
fs = (root / 'fs/fs_mres.s').read_text()
def leaf(src, start, end):
    a = src.index(start)
    return src[a:src.index(end, a)]
constants = {}
for src in (mm, proc):
    for line in src.splitlines():
        if line.strip().startswith('.equ '):
            name, value = line.strip()[5:].split(',', 1)
            if name in constants and constants[name] != value:
                raise ValueError('Conflicting constant: ' + name)
            constants[name] = value
parts = ['.text', '\n'.join('.equ '+a+','+b for a,b in constants.items()),
         '\n'.join('.globl '+x for x in ('mm_compact','mm_alloc','mm_free','mm_pin','mm_unpin','mm_is_pinned','mm_alloc_aligned','mm_alloc_aligned_noreclaim','mm_extent_insert','vm_extent_move','fs_move_words','proc_runq_add','proc_runq_remove')),
         leaf(mm, 'mm_delete:\n', '; Move one process extent'),
         leaf(mm, 'mm_move_extent:\n', '; int mm_alloc_aligned(words'),
         leaf(mm, 'mm_arena_fits:\n', '; int mm_free(base'),
         leaf(mm, 'mm_free:\n', '\n        .bss\n'),
         leaf(vm, 'vm_extent_move:\n', '/**'),
         leaf(fs, 'fs_copy_words:\n', '        .globl  fs_zero_words'),
         leaf(proc, 'proc_runq_add:\n', '/**')]
target.write_text('\n'.join(parts))
PYMM
cat > "$work/context.s" <<'ASM'
        .bss
        .globl file_table
file_table: .block 1
        .globl proc_timer_clock
proc_timer_clock: .block 1
        .globl proc_timer_next
proc_timer_next: .block 1
ASM

for case in full-path pin-compact allocator-compact; do
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
        --start 1000 --step-limit 300000 --timeout 25 --workdir "$work/$case" \
        --name "mm-$case" --expect __test_exit=0 \
        "$self/daimos-test-crt0.s" "$self/daimos-mm-$case.s" \
        "$work/production.s" "$work/context.s" \
        "$DAIMOS_REPO/system/kernel/core/ret.s"
done

# Run the additional original host assertions against this same native code.
kernel="$DAIMOS_REPO/system/kernel"
inc="-I$kernel/mm -I$kernel/proc -I$kernel/core -I$kernel/fs -I$kernel/drivers -I$kernel/modules -I$kernel/storage -I$PDP10_PREFIX/include"
# Same original production slot-policy leaf used by the native boot suite.
python3 - "$kernel/proc/proc_boot.c" "$work/slots.c" <<'PYSLOTS'
from pathlib import Path
import sys
src = Path(sys.argv[1]).read_text()
a = src.index('unsigned int\nproc_slots_for_core(')
b = src.index('\n}', a) + 2
Path(sys.argv[2]).write_text('#include "proc.h"\n' + src[a:b] + '\n')
PYSLOTS
cat > "$work/reclaim.s" <<'ASM'
        .text
        .globl fs_memory_reclaim
        .globl proc_swap_reclaim
fs_memory_reclaim:
proc_swap_reclaim:
        seto 1,
        popj 17,
        .bss
        .globl __test_exit
__test_exit: .block 1
ASM
for source in "$self/daimos-mm-relocation-state.c" "$kernel/mm/mm_boot.c" "$work/slots.c"; do
    name=$(basename "$source" .c)
    "$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $inc \
        -S "$source" -o "$work/$name.s" > "$work/$name.log" 2>&1 || {
        cat "$work/$name.log" >&2; exit 1;
    }
done
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode go \
    --start 1000 --timeout 30 --workdir "$work/relocation-state" --name mm-relocation-state \
    --expect __test_exit=0 "$self/daimos-test-crt0.s" \
    "$work/daimos-mm-relocation-state.s" "$work/mm_boot.s" "$work/slots.s" \
    "$work/production.s" "$work/context.s" "$work/reclaim.s" \
    "$kernel/core/ret.s"
