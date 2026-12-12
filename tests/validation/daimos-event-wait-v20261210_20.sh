#!/bin/sh
# Execute the actual admission and WAIT leaves with controlled delivery/wait.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k="$DAIMOS_REPO/system/kernel"
w=$(mktemp -d "$TMPDIR/event-wait-v20261210_20.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
s="$k/proc/proc_pdp6.s"
{
 awk '/^[[:space:]]*\.equ[[:space:]]/ {print}' "$s"
 printf '.text\n.globl proc_event_send\n.globl proc_wait_status\n'
 printf '.globl proc_adopt_children_pdp6\n.globl proc_trim_high\n.globl proc_parent_waitable_v1768\n'
 sed -n '/^proc_adopt_children_pdp6:$/,/^\/\*\*$/p' "$s" | sed '$d'
 sed -n '/^proc_trim_high:$/,/^\/\*\*$/p' "$s" | sed '$d'
 sed -n '/^proc_slot_ptr:$/,/^\/\*\*$/p' "$s" | sed '$d'
 sed -n '/^proc_event_send:$/,/^; int proc_has_live_user(void)$/p' "$s" | sed '$d'
 sed -n '/^proc_wait_status:$/,/^\/\*\*$/p' "$s" | sed '$d'
 printf '.globl proc_notify_parent\n.globl proc_runq_add\n'
 printf '.globl proc_runq_remove\n.globl proc_wakeup_event\n'
 sed -n '/^proc_runq_add:$/,/^\/\*\*$/p' "$s" | sed '$d'
 sed -n '/^proc_wakeup_event:$/,/^; Test-only written-stack high-water/p' "$s" | sed '$d'
 sed -n '/^proc_notify_parent:$/,/^; int proc_control(/p' "$s" | sed '$d'
} > "$w/leaf.s"
for cpu in pdp6 ka10; do
 "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 120000 --timeout 20 --workdir "$w/$cpu" --name "event-wait-$cpu-v20" --expect __test_exit=0 "$self/daimos-test-crt0-v1.s" "$w/leaf.s" "$k/core/ret.s" "$self/daimos-event-wait-v20261210_20.s"
done
