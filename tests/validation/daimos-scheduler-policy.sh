#!/bin/sh
# Current native selector and runqueue, original deterministic policy cases.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-scheduler-policy.XXXXXXXX")
echo "Scheduler policy evidence: $work"
kernel="$DAIMOS_REPO/system/kernel"
src="$kernel/proc/proc_pdp6.s"
{
    printf '.text\n.globl proc_sched_resched_select\n.globl proc_sched_tick_select\n.globl proc_runq_add\n.globl proc_runq_remove\n'
    sed -n '/^        \.equ    PROC_WORDS,3$/,/^        \.text$/p' "$src"
    sed -n '/^proc_sched_resched_select:$/,/^\/\*\*$/p' "$src" | sed '$d'
    sed -n '/^proc_runq_add:$/,/^\/\*\*$/p' "$src" | sed '$d'
    printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n'
} > "$work/production.s"
inc="-I$kernel/proc -I$kernel/mm -I$kernel/core -I$kernel/fs -I$kernel/drivers -I$kernel/modules -I$kernel/storage -I$PDP10_PREFIX/include"
"$PDP10_PREFIX/bin/kcc" -Pgnu99 -O -x=pdp6 -m=gas $inc \
    -S "$self/daimos-scheduler-policy.c" -o "$work/test.s" > "$work/compile.log" 2>&1 || {
    cat "$work/compile.log" >&2; exit 1;
}
# The same PDP-6-compatible instruction stream is shared by KA10.
for machine in pdp6 ka10; do
    "$PDP10_PREFIX/bin/p10run" --machine "$machine" --emulator simh \
        --mode deposit --exec-mode go --start 1000 --timeout 30 \
        --workdir "$work/$machine" --name scheduler-policy \
        --expect __test_exit=0 "$self/daimos-test-crt0.s" "$work/test.s" \
        "$work/production.s" "$kernel/core/ret.s"
done
