#!/bin/sh
# Native PDP-6 compaction -> MM move -> real VM, FS copy and runqueue.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-mm-apr-relocation.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
{
 printf '%s\n' '.text' '.globl mm_compact' '.globl mm_alloc_aligned' '.globl mm_alloc_aligned_noreclaim' '.globl vm_extent_move' '.globl vm_activate_current' '.globl mm_extent_insert' '.globl fs_move_words' '.globl proc_runq_add' '.globl proc_runq_remove' \
  '.equ MM_TYPE_PROCESS,1' '.equ MM_ALLOC_LOW,0' '.equ MM_ALLOC_HIGH,1' '.equ VM_EXTENT_ALIGN_WORDS,02000' \
  '.equ PROC_STATE_LH_MASK,0700000' '.equ PROC_STATE_RUN,0200000' '.equ MM_ERR_FRAGMENTED,-2' '.equ MM_ERR_DESCRIPTORS,-3' '.equ PROC_NO_SLOT,0400'
 sed -n '/^mm_delete:/,/^; int mm_alloc_aligned_noreclaim/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 sed -n '/^mm_alloc_aligned_noreclaim:/,/^; Move one process extent upward/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 sed -n '/^mm_move_extent:/,/^; int mm_alloc(words,type,owner,preference,basep)/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 sed -n '/^mm_arena_fits:/,/^mm_alloc_aligned:/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 sed -n '/^mm_alloc_aligned:/,/^; int mm_free(base,type,owner)/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 sed -n '/^vm_activate_current:/,/^        popj    17,/p' "$DAIMOS_REPO/system/kernel/proc/vm_pdp6.s"
 sed -n '/^vm_extent_move:/,/^\/\*\*/p' "$DAIMOS_REPO/system/kernel/proc/vm_pdp6.s" | sed '$d'
 sed -n '/^fs_copy_words:/,/^        \.globl  fs_zero_words/p' "$DAIMOS_REPO/system/kernel/fs/fs_mres.s" | sed '$d'
 sed -n '/^        \.equ    PROC_WAIT_LH_MASK,/p; /^        \.equ    PROC_WAIT_EVENT_LH,/p; /^        \.equ    PROC_TIMER_/p' "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s"
 sed -n '/^proc_runq_add:/,/^\/\*\*/p' "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" | sed '$d'
 printf '%s\n' '.bss' '.globl file_table' 'file_table: .block 1' \
  '.globl proc_timer_clock' 'proc_timer_clock: .block 1' \
  '.globl proc_timer_next' 'proc_timer_next: .block 1'
} > "$work/production.s"
cat > "$work/no-reclaim.s" <<'ASM'
        .text
        .globl fs_memory_reclaim
        .globl proc_swap_reclaim
fs_memory_reclaim:
proc_swap_reclaim:
        halt .
ASM
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step --start 1000 \
 --step-limit 300000 --timeout 25 --workdir "$work/apr" --name mm-apr-handoff \
 --expect __test_exit=0 "$self/daimos-test-crt0.s" \
 "$self/daimos-mm-apr-handoff.s" "$work/production.s" "$work/no-reclaim.s" \
 "$DAIMOS_REPO/system/kernel/core/ret.s" >/dev/null
echo 'PASS: production compaction, VM, FS move, runqueue and APR handoff'
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step --start 1000 \
 --step-limit 300000 --timeout 25 --workdir "$work/run" --name daimos-mm-alloc-user-fetch \
 --set "break 0102" --expect __test_exit=1 --examine 020200 --report "$work/user-fetch.report" "$self/daimos-test-crt0.s" \
 "$self/daimos-mm-alloc-user-fetch.s" "$work/production.s" "$DAIMOS_REPO/system/kernel/core/ret.s" >/dev/null
grep -Eq 'Breakpoint, PC: 000102' "$work/user-fetch.report" || {
 echo 'user-fetch: relocated user instructions did not reach logical 0102' >&2; exit 1;
}
grep -Eq '^0*20200:[[:space:]]+0*12345([[:space:]]|$)' "$work/user-fetch.report" || {
 echo 'user-fetch: relocated user MOVEM did not write the expected physical result' >&2;
 grep -A2 '__P10RUN_EXAMINE__ 020200' "$work/user-fetch.report" >&2 || :; exit 1;
}
printf '%s\n' 'daimos-mm-alloc-user-fetch: PASS (relocated user instruction fetch and mapped MOVEM)'
