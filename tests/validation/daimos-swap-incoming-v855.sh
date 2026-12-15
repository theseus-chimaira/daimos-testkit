#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-incoming-v855.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
{
 printf '.equ PROC_SWAP_MOUNT_SHIFT,022\n.equ EXEC_DXR_F_COMPRESSED,0100000\n.globl proc_swap_reload_pure\n.globl proc_swap_unpack_backing\n'
 printf '.globl blockset_direct_configure\n.globl backstore_read\n.globl backstore_write\n'
 printf '.globl proc_swap_exchange_preflight\n.globl proc_swap_exchange_live\n'
 printf '.equ PROC_SWAP_TEXT_SHIFT,026\n.equ PROC_SWAP_TEXT_MASK,037777\n.equ EXEC_USER_ORIGIN,020\n.equ PROC_UAREA_RH,0400000\n.equ PROC_SWAP_BACKING_OFFSET,0506\n'
 printf '.text\n.equ MM_TYPE_PROCESS,1\n.equ MM_PIN_FIELD,03770000000\n.equ MM_PIN_ONE,010000000\n.equ PROC_TRANSITION_RH,0200000\n.globl mm_process_shrink_pinned\n.globl mm_process_transfer_pinned\n.globl mm_unpin\n.globl proc_swap_exchange_stage\n.globl proc_swap_exchange_run\n.globl proc_swap_exchange_commit\n.globl proc_swap_exchange_mm\n.globl proc_swap_exchange_pure\n.globl proc_swap_exchange_records\n.globl proc_swap_exchange_account\n.globl proc_swap_exchange_publish\n'
 sed -n '/^proc_swap_exchange_records:$/,/^; Commit a prepared, already-transferred exchange/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_run:$/,/^; Validate live process storage before any irreversible exchange/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_preflight:$/,/^; int proc_swap_exchange_mm/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_live:$/,/^; int proc_swap_exchange_backing/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_backing:$/,/^; int proc_swap_exchange_preflight/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_skip_words:$/,/^\.if PROC_SWAP_VERIFY_PURE/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^backstore_verify_allocated:$/,/^; int backstore_extend(first,old_blocks,new_blocks)/p' "$DAIMOS_REPO/system/kernel/storage/backstore.s" | sed '$d'
 sed -n '/^backstore_extend:$/,/^; void backstore_free(kword_t first, kword_t blocks)/p' "$DAIMOS_REPO/system/kernel/storage/backstore.s" | sed '$d'
 sed -n '/^mm_process_verify_pinned:$/,/^; AC1=base, AC2=+1\/-1/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 printf '.data\nmm_arena_count: .word 0\nmm_arenas: .word 0\n.text\n'
 sed -n '/^proc_swap_exchange_commit:$/,/^; int proc_swap_exchange_run/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_mm:$/,/^; int proc_swap_exchange_prepare_ram/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_pure:$/,/^; int proc_swap_exchange_records/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_sector:$/,/^; int proc_swap_exchange_stage/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_stage:$/,/^; int proc_swap_exchange_pure/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^proc_swap_exchange_prepare_ram:$/,/^proc_swap_skip_words:$/p' "$DAIMOS_REPO/system/kernel/proc/proc_swap_pdp6.s" | sed '$d'
 sed -n '/^mm_find_base:$/,/^; int mm_is_pinned/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 sed -n '/^mm_pin_adjust:$/,/^        .bss/p' "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
 sed -n '/^backstore_free:$/,/^        \.bss/p' "$DAIMOS_REPO/system/kernel/storage/backstore.s" | sed '$d'
 sed -n '/^blockset_direct_configure:$/,/^blockset_tail_blocks:$/p' "$DAIMOS_REPO/system/kernel/fs/fs_mres.s" | sed '$d'
 sed -n '/^fs_zero_words:$/,/^        \.globl  fs_zero_block_workspace/p' "$DAIMOS_REPO/system/kernel/fs/fs_mres.s" | sed '$d'
 sed -n '/^proc_swap_unpack_backing:$/,/^; Transient executable backing reservation/p' "$DAIMOS_REPO/system/kernel/proc/proc_pure_backing_pdp6.s" | sed '$d'
 if test -f "$DAIMOS_REPO/system/kernel/proc/proc_storage_exchange.s"; then
     cat "$DAIMOS_REPO/system/kernel/proc/proc_storage_exchange.s"
 fi
 if test -f "$DAIMOS_REPO/system/kernel/proc/proc_swap_reload.s"; then
     cat "$DAIMOS_REPO/system/kernel/proc/proc_swap_reload.s"
 fi
} > "$work/leaves.s"
sed -i 's/^proc_swap_exchange_pure:$/proc_swap_exchange_pure_impl_v855:/' "$work/leaves.s"
printf '.globl proc_swap_exchange_pure_impl_v855\n' >> "$work/leaves.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step --start 1000 --step-limit 200000 --timeout 20 --workdir "$work/run" --name incoming-v855 --expect __test_exit=0 "$self/daimos-test-crt0.s" "$work/leaves.s" "$DAIMOS_REPO/system/kernel/proc/proc_storage_runtime.s" "$self/daimos-swap-incoming-v855.s" > "$work/log" 2>&1 || { tail -35 "$work/log" >&2; exit 1; }
echo 'v855: native PDP-6 incoming writable image before PURE reload PASS'
