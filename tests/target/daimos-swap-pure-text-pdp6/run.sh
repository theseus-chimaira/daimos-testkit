#!/bin/sh
set -eu
: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
: "${TMPDIR:?TMPDIR must be set}"

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work="$TMPDIR/daimos-swap-pure-text-pdp6-$$"
mkdir -p "$work"
trap 'if [ "${KEEP_TEST:-0}" = 1 ]; then echo "I/O evidence: $work"; else rm -rf "$work"; fi' EXIT HUP INT TERM

cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
p10run="$PDP10_PREFIX/bin/p10run"
kernel="$DAIMOS_REPO/system/kernel"
decoder="$DAIMOS_REPO/system/stand/pdp6/common/block_decompressor.inc"

cat >"$work/decoder.s" <<EOF_ASM
        .text
        .globl  install_block_decoder
install_block_decoder:
        movei   1,d6b_image_start
        hrl     1,1
        hrri    1,062
        blt     1,062+(d6b_image_end-d6b_image_start)-1
        popj    17,
        .include "$decoder"
EOF_ASM

compile_test()
{
    mode=$1
    extra=$2
    "$cc" -std=c99 -Os ${EXTRA_TEST_FLAGS:-} $extra \
        -I"$kernel/core" -I"$kernel/fs" -I"$kernel/mm" \
        -I"$kernel/proc" -I"$kernel/storage" \
        -S "$here/test.c" -o "$work/test-$mode.s"
}

compile_swap()
{
    mode=$1
    verify=$2
    "$cc" -std=c99 -Os -DPROC_SWAP_TRANSACTIONS_PDP6_ASM=1 \
        -DPROC_SWAP_SERVICE_PDP6_ASM=1 -DPROC_SWAP_RECLAIM_PDP6_ASM=1 \
        -DPROC_SWAP_VERIFY_PURE="$verify" \
        -I"$kernel/core" -I"$kernel/drivers" -I"$kernel/fs" -I"$kernel/mm" \
        -I"$kernel/modules" -I"$kernel/proc" -I"$kernel/storage" \
        -S "$kernel/proc/vm_pdp6_swap.c" -o "$work/swap-c-$mode.s"
    {
        cat "$work/swap-c-$mode.s"
        echo ".equ PROC_SWAP_VERIFY_PURE,$verify"
        # Match the production swap transaction implementation exactly.
        # Modern proc_swap_pdp6.s also contains separate two-process
        # exchange orchestration, which needs unrelated MM service leaves.
        # This target tests actual PURE swap out/in, not exchange. Retain
        # the production constants and native transaction bodies, without
        # adding unused exchange dependencies or fake successful stubs.
        # Export only transaction entries: the original file declares
        # MRES service globals that are not linked in this target fixture.
        printf '.text\n.globl proc_swap_out\n.globl proc_swap_in\n'
        sed -n '/^[[:space:]]*\.equ[[:space:]]/p' \
            "$kernel/proc/proc_swap_pdp6.s"
        sed -n '/^proc_swap_skip_words:$/,/^proc_swap_mres_service:$/p' \
            "$kernel/proc/proc_swap_pdp6.s" | sed '$d'
        # Installed service entry aliases, not a second implementation.
        printf '.globl proc_swap_reclaim\n.globl proc_swap_term\n.globl proc_swap_storage_invariant\n'
        sed -n '/^proc_swap_mres_terminal:$/,/^        \.equ    PROC_WORDS,3$/p' "$kernel/proc/proc_swap_pdp6.s" | sed '$d;s/^proc_swap_mres_terminal:$/proc_swap_term:/'
        printf '.globl proc_swap_service_one\n'
        sed -n '/^proc_swap_mres_service:$/,/^proc_swap_mres_reclaim:$/p' "$kernel/proc/proc_swap_pdp6.s" | sed '$d;s/^proc_swap_mres_service:$/proc_swap_service_one:/'
        sed -n '/^proc_swap_mres_reclaim:$/,$p' "$kernel/proc/proc_swap_pdp6.s" | sed 's/^proc_swap_mres_reclaim:$/proc_swap_reclaim:/'
        sed -n '/^proc_swap_storage_invariant:$/,$p' "$kernel/proc/proc_swap_entry.s"
        cat "$kernel/proc/proc_pure_backing_pdp6.s"
        sed -n '1,/^; int proc_storage_exchange_modes/p' "$kernel/proc/proc_storage_runtime.s"
        if test -f "$kernel/proc/proc_swap_reload.s"; then
            cat "$kernel/proc/proc_swap_reload.s"
        fi
        # The production optional PURE verifier uses the SWAP-MRES-owned
        # scratch sector, not the filesystem's potentially busy DMA buffer.
        # Include that exact production BSS leaf only in the verify image.
        if [ "$verify" = 1 ]; then
            printf '.bss\n.globl proc_swap_sector_buffer\n'
            sed -n '/^proc_swap_sector_buffer:$/,/^        \.text$/p' \
                "$kernel/proc/proc_swap_pdp6.s" | sed '$d'
            printf '.text\n'
        fi
    } >"$work/swap-$mode.s"
}

# Link the native allocator, exact owner proof, pins and free operations.
# Actual MM, VM, swap reclaim, scheduler, and bitmap; only provider I/O is modeled.
python3 - "$kernel/mm/mm_pdp6.s" "$work/mm.s" <<'PYMM'
from pathlib import Path
import sys
src = Path(sys.argv[1]).read_text()
def leaf(a, b):
    start = src.index(a)
    return src[start:src.index(b, start)]
parts = ['.text', '\n'.join(x for x in src.splitlines() if x.strip().startswith('.equ ')),
         '\n'.join('.globl ' + x for x in ('mm_alloc', 'mm_compact', 'mm_arena_fits', 'mm_alloc_aligned', 'mm_alloc_aligned_noreclaim', 'mm_pin', 'mm_unpin', 'mm_is_pinned', 'mm_free', 'mm_process_verify_pinned')),
         leaf('mm_delete:\n', '; Move one process extent'),
         leaf('mm_move_extent:\n', '; int mm_alloc_aligned(words'),
         leaf('mm_arena_fits:\n', '; int mm_free(base'),
         leaf('mm_free:\n', '\n        .bss\n')]
Path(sys.argv[2]).write_text('\n'.join(parts))
PYMM
{
    printf '.text\n.globl vfs_dtfs_owner_admit\n'
    sed -n '/^vfs_dtfs_owner_admit:$/,/^; v1562: acquire a temporary/p' \
        "$kernel/fs/vfs.s" | sed '$d'
} > "$work/admission.s"

# Reuse native VM relocation/destruction, overlap-safe copy and runqueue leaves.
{
    printf '.text\n.globl vm_extent_move\n.globl vm_space_destroy\n'
    sed -n '/^vm_xip_owns:$/,/^\/\*\* @brief Program/p' "$kernel/proc/vm_pdp6.s" | sed '$d'
    sed -n '/^vm_space_destroy:$/,/^\/\*\*$/p' "$kernel/proc/vm_pdp6.s" | sed '$d'
    sed -n '/^vm_extent_move:$/,/^\/\*\*$/p' "$kernel/proc/vm_pdp6.s" | sed '$d'
    printf '.globl fs_move_words\n'
    sed -n '/^fs_copy_words:$/,/^        \.globl  fs_zero_words/p' "$kernel/fs/fs_mres.s" | sed '$d'
} > "$work/vm.s"
{
    printf '.text\n.globl proc_runq_add\n.globl proc_runq_remove\n.globl proc_sched_resched_select\n.globl proc_sched_tick_select\n'
    sed -n '/^        \.equ    PROC_WORDS,3$/,/^        \.text$/p' "$kernel/proc/proc_pdp6.s"
    sed -n '/^proc_sched_resched_select:$/,/^\/\*\*$/p' "$kernel/proc/proc_pdp6.s" | sed '$d'
    sed -n '/^proc_runq_add:$/,/^\/\*\*$/p' "$kernel/proc/proc_pdp6.s" | sed '$d'
    # Nonfatal event entry, CONT body, shared return and parent notification.
    # Fatal delivery and current-slot context switches are outside this fixture.
    printf '.globl proc_event_apply\n'
    sed -n '/^proc_event_apply:$/,/^proc_event_fatal:$/p' "$kernel/proc/proc_pdp6.s" | sed '$d'
    sed -n '/^proc_event_fatal_other_done:$/,/^proc_event_fatal_other_close_fail:$/p' "$kernel/proc/proc_pdp6.s" | sed '$d'
    sed -n '/^proc_event_fatal_close_busy:$/,/^proc_event_send:$/p' "$kernel/proc/proc_pdp6.s" | sed '$d'
    sed -n '/^proc_notify_parent:$/,/^; kword_t proc_scope_id/p' "$kernel/proc/proc_pdp6.s" | sed '$d'
    printf 'proc_event_fatal:\nevt_def_bits:\n        halt .\n'
} > "$work/scheduler.s"

# KINIT table construction is tested with the same real allocator/bitmap.
"$cc" -std=c99 -Os -I"$kernel/core" -I"$kernel/fs" -I"$kernel/mm" \
    -I"$kernel/proc" -I"$kernel/storage" \
    -S "$kernel/proc/proc_swap_boot.c" -o "$work/swap-boot.s"
{
    printf '.text\n.globl backing_region_blocks\n'
    sed -n '/^backing_region_blocks:$/,/^; Register provider ABI/p' "$kernel/fs/fs_mres.s" | sed '$d'
} > "$work/region.s"

compile_test normal ""
compile_swap normal 0

PDP10_PREFIX="$PDP10_PREFIX" "$p10run" \
    --machine pdp6 --mode deposit --exec-mode go --timeout 10 \
    --workdir "$work/run" --name daimos-swap-pure-text-pdp6 \
    --expect daimos_swap_pure_text_pdp6_result=0 --report "$work/report.txt" \
    "$here/start.s" "$work/test-normal.s" "$here/stubs.s" "$work/swap-normal.s" "$work/mm.s" "$work/admission.s" \
    "$kernel/core/d6block_vfs_fixed.s" "$work/decoder.s" "$kernel/core/ret.s" \
    "$kernel/proc/proc_swap_victim.s" "$kernel/storage/backstore.s" "$work/vm.s" "$work/scheduler.s" "$work/swap-boot.s" "$work/region.s"

compile_test verify "-DTEST_VERIFY_PURE=1"
compile_swap verify 1

PDP10_PREFIX="$PDP10_PREFIX" "$p10run" \
    --machine pdp6 --mode deposit --exec-mode go --timeout 10 \
    --workdir "$work/run-verify" --name daimos-swap-pure-verify-pdp6 \
    --expect daimos_swap_pure_text_pdp6_result=1 \
    --report "$work/report-verify.txt" \
    "$here/start.s" "$work/test-verify.s" "$here/stubs.s" "$work/swap-verify.s" "$work/mm.s" "$work/admission.s" \
    "$kernel/core/d6block_vfs_fixed.s" "$work/decoder.s" "$kernel/core/ret.s" \
    "$kernel/proc/proc_swap_victim.s" "$kernel/storage/backstore.s" "$work/vm.s" "$work/scheduler.s" "$work/swap-boot.s" "$work/region.s"

printf '%s\n' "daimos-swap-pure-text-pdp6: PASS (raw/compressed PURE suffix swap, backing pinning, full payload, rollback, victim ranking/pins, multi-victim reclaim, overlap-slide, swapped fairness/CONT, VM destruction, KINIT table and reserve, verifier assertion)"
