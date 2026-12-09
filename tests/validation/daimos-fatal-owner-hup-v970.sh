#!/bin/sh
# Native PDP-6: irreversible APR/EXEC FILE cleanup stays on the owner stack.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-fatal-owner-hup-v970.XXXXXX")
trap 'if [ "${KEEP_TEST:-0}" != 1 ]; then rm -rf "$work"; fi' EXIT HUP INT TERM
{
    printf '.text\n.globl proc_fatal_close_current_v879\n.equ PROC_FILE_TABLE_OFFSET,026\n.equ PROC_FDCTL_OFFSET,024\n'
    printf '.equ PROC_FATAL_CLOSE_BIT,4\n.equ PROC_TRANSITION_RH,0200000\n.equ PROC_FINALIZE_OFFSET,067\n.equ PROC_FINALIZE_MARK_LH,0400000\n'
    printf '.equ PROC_WAIT_EVENT_LH,020000\n.equ PROC_WAIT_INTR_LH,060000\n'
    printf '.equ CTX_PC,020\n'
    printf '.equ PROC_WAIT_LH_MASK,060000\n'
    printf '.equ PROC_STATE_LH_MASK,0700000\n.equ PROC_STATE_SLEEP,0300000\n'
    sed -n '/^proc_fatal_close_current_v879:$/,/^\/\*\*$/p' \
        "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" | sed '$d'
    printf '.globl proc_deferred_term_check_v926\n'
    sed -n '/^proc_deferred_term_check_v926:$/,/^        popj 17,$/p' \
        "$DAIMOS_REPO/system/kernel/proc/mach_user_pdp6.s" > "$work/helper.s"
    printf '.equ PROC_CRED_OFFSET,066\n.equ PROC_TIMER_TAG_RH,0400000\n'
    printf '.globl proc_event_apply\n'
    sed -n '/^proc_event_apply:$/,/^proc_event_nonfatal:/p' \
        "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" | sed '$d'
    # The native fixture does not exercise the foreign provider-wait or
    # normal runqueue wakeup paths referenced by the current event leaf.
    printf '.globl fs_provider_wait_event_v917\nfs_provider_wait_event_v917:\n popj 17,\n'
    printf '.globl proc_runq_add\nproc_runq_add:\n popj 17,\n'
} > "$work/leaf.s"
cat "$work/helper.s" >> "$work/leaf.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --start 1000 --step-limit 250000 --timeout 20 \
    --workdir "$work/run" --name fatal-owner-hup-v970 --expect __test_exit=0 \
    "$self/daimos-test-crt0-v1.s" "$work/leaf.s" \
    "$self/daimos-fatal-owner-hup-v970.s" > "$work/log" 2>&1 || {
        printf 'v879 diagnostic workdir: %s\n' "$work" >&2
        tail -45 "$work/log" >&2
        exit 1
    }
echo 'v926: owner-return HUP consumed once; private FILE failures/retries PASS'
