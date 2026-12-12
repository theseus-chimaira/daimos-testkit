#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/tty-data-policy-v20261210_19.XXXXXX")
trap 'if [ "${KEEP_TEST:-0}" = 1 ]; then echo "TTY evidence: $work"; else rm -rf "$work"; fi' EXIT HUP INT TERM
{
    printf '.text\n.equ PROC_FDCTL_OFFSET,024\n.globl proc_control_tty_owned\n'
    sed -n '/^proc_control_tty_owned:$/,/^proc_control_tty_detach:$/p' "$k/proc/proc_pdp6.s" | sed '$d'
    printf '.globl proc_tty_read_enter\n.globl proc_tty_input\n.globl proc_tty_output\n'
    sed -n '/^tty_current_owned_v20261210_19:$/,$p' "$k/drivers/tty_canon_v20261210_6.s"
    printf '.globl proc_tty_pending_take\n.globl proc_tty_pending_store\n.globl proc_tty_mode_set\n'
    sed -n '/^proc_tty_pending_take:$/,/^\/\*\*$/p' "$k/proc/proc_pdp6.s" | sed '$d'
    sed -n '/^proc_tty_mode_set:$/,/^; Idle-stack EXIT finalizer/p' "$k/proc/proc_resident_v20261210_1.s" | sed '$d'
} > "$work/policy.s"
for cpu in pdp6 ka10; do
    "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit \
        --exec-mode step --start 1000 --step-limit 100000 --timeout 20 \
        --workdir "$work/$cpu" --name "tty-policy-$cpu-v20261210_19" \
        --expect __test_exit=0 "$self/daimos-test-crt0-v1.s" \
        "$work/policy.s" "$k/core/ret.s" \
        "$self/daimos-tty-data-policy-v20261210_19.s" > "$work/$cpu.log" 2>&1 || {
            cat "$work/$cpu.log" >&2; exit 1;
        }
    cat "$work/$cpu.log"
done
echo 'PASS: shared ownership, NO_TTY/DETACHED, foreground, signals, byte I/O and packed pending/mode fields'
