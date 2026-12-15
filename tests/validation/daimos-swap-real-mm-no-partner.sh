#!/bin/sh
# Native PDP-6: actual allocator occupancy -> no-partner -> real MM free.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-swap-real-mm-no-partner.XXXXXX")
trap 'if [ "${KEEP_TEST:-0}" != 1 ]; then rm -rf "$work"; else echo "v1313 work: $work"; fi' EXIT HUP INT TERM

python3 - "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" \
    "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" \
    "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" \
    "$work/production.s" "$work" <<'PY'
from pathlib import Path
import sys

mm, swap, sched, target, work = (Path(x) for x in sys.argv[1:])
mm = mm.read_text()
swap = swap.read_text()
sched = sched.read_text()

def leaf(text, start, end):
    assert text.count(start) == 1, 'missing unique source anchor ' + start
    remainder = text.split(start, 1)[1]
    assert end in remainder, 'missing leaf end anchor ' + end
    return start + remainder.split(end, 1)[0]

parts = [
    '.text\n.globl proc_swap_mres_service\n'
    '.globl mm_alloc_aligned\n.globl mm_alloc_aligned_noreclaim\n'
    '.globl mm_free\n.globl mm_extent_insert\n'
    '.equ PROC_TIMER_DUE_LH,0200000\n'
    '.equ PROC_TIMER_CLOCK_MASK,0377777\n',
    '\n'.join(line for line in mm.splitlines() if line.startswith('        .equ    ')) + '\n',
    leaf(mm, 'mm_delete:\n', '\n; int mm_alloc_aligned_noreclaim'),
    leaf(mm, 'mm_alloc_aligned_noreclaim:\n', '\n; Move one process extent'),
    leaf(mm, 'mm_compact:\n', '\n; int mm_alloc_aligned(words'),
    leaf(mm, 'mm_arena_fits:\n', '\n; int mm_alloc_aligned(words'),
    leaf(mm, 'mm_alloc_aligned:\n', '\n; int mm_free(base'),
    leaf(mm, 'mm_free:\n', '\n; int mm_process_transfer'),
    '.equ PROC_SCHED_SWAP_REQUEST,0400\n'
    '.equ PROC_SLOT_MASK,0377\n'
    '.equ PROC_STATE_RUN,2\n'
    '.equ PROC_TRANSITION_RH,0200000\n'
    '.equ PROC_SCHED_READY_ONCE,01000\n'
    '.equ SYS_EVENT_TERM,1\n'
    '.equ PROC_FINALIZE_OFFSET,067\n'
    '.equ PROC_FINALIZE_MARK_LH,0400000\n'
    '.equ PROC_SWAP_RETRY_LH,040000\n'
    '.equ PROC_SWAP_RETRY_TICKS,0100\n',
    leaf(swap, 'proc_swap_mres_service:\n',
         '\nproc_swap_mres_reclaim:\n'),
    # Use the exact production PI6 timekeeping/cooldown instructions.
    # The native fixture substitutes a return only after the original
    # proc_sched_timer_done frontier, before hardware PI6 dispatch.
    '.globl proc_sched_pi_tick\n' +
    leaf(sched, 'proc_sched_pi_tick:\n', '\nproc_sched_timer_done:\n') +
    '\nproc_sched_timer_done:\n        popj    17,\n',
    # Production candidate gate: while backoff is nonzero choose the
    # normal run queue, but after expiry request swap-in from slot 0.
    '.globl proc_select_rt_normal_swap\n' +
    leaf(sched, 'proc_select_rt_normal_swap:\n',
         '\nproc_select_runq_start:\n') +
    '\nproc_select_runq_start:\n'
    '        aos     independent_run\n'
    '        popj    17,\n'
    'proc_select_none:\n'
    '        popj    17,\n',
]
joined = '\n'.join(parts)
for label in ('mm_alloc_nr_nomem:', 'mm_alloc_aligned_pressure:',
              'mm_compact_scan:', 'proc_swap_service_no_pair:',
              'proc_swap_service_restore_done:'):
    assert label in joined, 'missing actual source path ' + label
target.write_text(joined)

# These mutations must be rejected by the executable PDP-6 test,
# not merely by a text pattern or a simulated failure status.
mutants = (
    ('pressure-collapse', 'mm_alloc_nr_nomem:\n        seto    1,',
     'mm_alloc_nr_nomem:\n        setz    1,'),
    ('no-filesystem-reclaim',
     'mm_alloc_aligned_pressure:\n        caige   016,2',
     'mm_alloc_aligned_pressure:\n        caige   016,0'),
    ('no-swap-reclaim', '        caige   016,3\n'
     '        jrst    mm_alloc_aligned_pressure',
     '        caige   016,2\n'
     '        jrst    mm_alloc_aligned_pressure'),
    ('lost-cooldown', '        movei   1,0100\n'
     '        movem   1,proc_swap_pressure_ticks\n'
     '        pop     17,1',
     '        setz    1,\n'
     '        movem   1,proc_swap_pressure_ticks\n'
     '        pop     17,1'),
    ('no-clock-aging', '        sos     proc_swap_pressure_ticks',
     '        setz    1,'),
    ('skip-scheduler-gate',
     'proc_select_rt_normal_swap:\n'
     '        pushj   17,proc_select_retry\n'
     '        jumpe   1,proc_select_runq_start',
     'proc_select_rt_normal_swap:\n'
     '        movei   1,1\n'
     '        jumpe   1,proc_select_runq_start'),
)
for name, old, new in mutants:
    assert joined.count(old) == 1, 'v1313 mutation anchor: ' + name
    (work / ('unsafe-' + name + '.s')).write_text(
        joined.replace(old, new, 1))
PY

sed -n '1,/^; int proc_storage_exchange_modes/p' \
    "$DAIMOS_REPO/system/kernel/proc/proc_storage_runtime.s" > "$work/storage.s"

"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --start 1000 --step-limit 350000 --timeout 30 \
    --workdir "$work/run" --name swap-real-mm \
    --expect __test_exit=0 \
    --expect alloc_fail=1 --expect alloc_success=1 \
    --expect pair_calls=3 --expect exchange_calls=0 \
    --expect fs_reclaim_calls=2 \
    --expect swap_reclaim_calls=1 \
    --expect event_calls=0 \
    --expect proc_timer_clock=0100 \
    --expect proc_swap_pressure_ticks=0 \
    "$self/daimos-test-crt0.s" "$work/storage.s" "$work/production.s" \
    "$self/daimos-swap-real-mm-no-partner.s" \
    > "$work/log" 2>&1 || {
        tail -65 "$work/log" >&2
        exit 1
    }
echo 'v1313: real production MM extent shortage, no eligible partner, '
echo 'v1315: 63 PI6 ticks retain cooldown, 64th expires it; real MM '
echo 'v1313: backing preserved, real MM owner free and resumed native '
echo 'v1313: slot-0 service PASS (not a full booted guest)'

for mutant in pressure-collapse no-filesystem-reclaim no-swap-reclaim \
    lost-cooldown no-clock-aging skip-scheduler-gate; do
    if "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode step --start 1000 --step-limit 350000 --timeout 30 \
        --workdir "$work/unsafe-$mutant" --name "unsafe-$mutant" \
        --expect __test_exit=0 \
        "$self/daimos-test-crt0.s" "$work/storage.s" \
        "$work/unsafe-$mutant.s" \
        "$self/daimos-swap-real-mm-no-partner.s" \
        > "$work/unsafe-$mutant.log" 2>&1; then
        echo "v1313: unsafe mutation accepted: $mutant" >&2
        exit 1
    fi
    grep -q '^FAIL:' "$work/unsafe-$mutant.log" || {
        echo "v1313: unsafe mutant did not reach executable assertion: $mutant" >&2
        tail -40 "$work/unsafe-$mutant.log" >&2
        exit 1
    }
    echo "v1313: rejected executable mutation: $mutant"
done
echo 'v1315: six executable allocator/scheduler/clock mutants rejected PASS'
