#!/bin/sh
# PDP-6 native test: an unpublished RUN must survive failed MM release.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-run-discard-reaper-v892.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
{
    printf '.text\n.globl proc_slot_discard\n.globl proc_finish_service_v881\n'
    printf '.equ PROC_WORDS,3\n.equ PROC_TRANSITION_RH,0200000\n'
    printf '.equ PROC_STATE_LH_MASK,0700000\n'
    printf '.equ PROC_FILE_TABLE_OFFSET,026\n.equ PROC_FDCTL_OFFSET,024\n'
    printf '.equ PROC_FINALIZE_OFFSET,067\n.equ PROC_FINALIZE_MARK_LH,0400000\n'
    printf '.equ PROC_FINALIZE_PREVM_LH,0100000\n'
    printf '.equ PROC_FATAL_CLOSE_BIT,4\n'
    printf '.equ CTX_PC,020\n'
    printf '.equ PROC_WAIT_LH_MASK,060000\n'
    sed -n '/^proc_finish_slot:$/,/^proc_uarea_release:$/p' \
        "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" | sed '$d'
    printf '.equ PROC_CRED_OFFSET,066\n.equ PROC_TIMER_CLOCK_MASK,0377777\n'
    printf '.equ PROC_FINISH_ARMED_LH_V1763,040000\n.equ PROC_SWAP_RETRY_LH,040000\n'
    sed -n '/^proc_parent_waitable_v1768:$/,/^\/\*\*$/p' "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" | sed '$d'
    sh "$self/pure-stack-lifetime-v1937/extract-stack-v1937.sh"
    sed -n '/^proc_slot_ptr:$/,/^\/\*\*$/p' "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" | sed '$d'
    printf '.text\nproc_scope_drain_v152: halt .\nproc_swap_service_one: halt .\n'
    sed -n '/^kret_zero:$/,/^kret_neg1:$/p' "$DAIMOS_REPO/system/kernel/core/ret.s" | sed '$d'
    sed -n '/^        \.globl  kret_restore7_v20261211_31$/,/^        popj    17,$/p' \
        "$DAIMOS_REPO/system/kernel/core/ret.s"
} > "$work/leaf.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --start 1000 --step-limit 450000 --timeout 20 \
    --workdir "$work/run" --name run-discard-reaper-v892 \
    --expect __test_exit=0 \
    "$self/daimos-test-crt0-v1.s" "$work/leaf.s" \
    "$self/daimos-run-discard-reaper-v892.s" > "$work/log" 2>&1 || {
        tail -65 "$work/log" >&2
        exit 1
    }
echo 'v892: RUN rollback MM refusal/retry, exact-once FREE, no zombie/HUP/WAIT PASS'
