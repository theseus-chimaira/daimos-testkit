#!/bin/sh
# v888: actual mm_free result for pinned versus inconsistent owner metadata.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-mm-failure-matrix-v955.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
{
    printf '.text\n.globl mm_free\n.globl mm_unpin\n.globl proc_control_getteardown_v886\n'
    printf '.equ MM_PIN_FIELD,03770000000\n.equ MM_PIN_ONE,010000000\n'
    sed -n '/^mm_delete:$/,/^; int mm_extent_insert/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^mm_find_base:$/,/^; int mm_is_pinned/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^mm_free:$/,/^; int mm_process_transfer_pinned/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^mm_pin_adjust:$/,/^[[:space:]]*\.bss$/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^mm_uarea_probe_v887:$/,/^; Find a fitting free gap/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    printf '.equ PROC_STATE_LH_MASK,0700000\n.equ PROC_FDCTL_OFFSET,024\n'
    printf '.equ PROC_FILE_TABLE_OFFSET,026\n.equ PROC_FATAL_CLOSE_BIT,4\n'
    printf '.equ PROC_TRANSITION_RH,0200000\n.equ PROC_FINALIZE_OFFSET,067\n'
    printf '.equ PROC_FINALIZE_MARK_LH,0400000\n'
    # The current GETTEARDOWN implementation also classifies PREVM.
    grep '^[[:space:]]*\.equ[[:space:]]*PROC_FINALIZE_PREVM_LH,' \
        "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s"
    printf 'proc_control_getteardown_v886:\n'
    sed -n '/^mfs_teardown_query_v20261210_24:$/,$p' \
        "$DAIMOS_REPO/system/kernel/fs/monitorfs_teardown_v20261210_24.s"
} > "$work/leaf.s"
printf '.text\n' >> "$work/leaf.s"
sed -n '/^        \.globl mach_pi_disable$/,$p' \
    "$DAIMOS_REPO/system/kernel/core/kcore_pi_pdp6.s" >> "$work/leaf.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --start 1000 --step-limit 220000 --timeout 25 \
    --workdir "$work/run" --name mm-failure-matrix-v955 --expect __test_exit=0 \
    "$self/daimos-test-crt0-v1.s" "$work/leaf.s" \
    "$self/daimos-mm-failure-matrix-v955.s" > "$work/log" 2>&1 || {
        tail -54 "$work/log" >&2
        exit 1
    }
echo 'v955: multi-pin busy, wrong-type/owner immutability, release after unpin PASS'
