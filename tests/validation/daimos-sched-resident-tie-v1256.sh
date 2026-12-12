#!/bin/sh
# Link and run the *actual* production PDP-6 selector, including a valid old
# variant proving its equal-priority disk-preference regression.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-sched-resident-tie-v1256.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
src="$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s"
{
    printf '.text\n.globl proc_sched_resched_select\n'
    sed -n '/^        \.equ    PROC_WORDS,3$/,/^        \.text$/p' "$src"
    sed -n '/^proc_sched_resched_select:$/,/^\/\*\*$/p' "$src" | sed '$d'
    printf '.text\n.globl kret_zero\n.globl kret_one\n.globl kret_neg1\n'
    sed -n '/^kret_zero:$/,/^kret_busy:$/p' "$DAIMOS_REPO/system/kernel/core/ret.s" | sed '$d'
    sed -n '/^        \.globl  kret_restore7_v20261211_31$/,/^        popj    17,$/p' \
        "$DAIMOS_REPO/system/kernel/core/ret.s"
} > "$work/selector.s"

python3 - "$work/selector.s" "$work/selector-old.s" <<'PY'
from pathlib import Path
import sys
source = Path(sys.argv[1]).read_text()
start = source.index('proc_select_rank_locality_v1256:\n')
end = source.index('proc_select_compare:\n', start)
if 'addi    2,0400\n' not in source[start:end]:
    raise SystemExit('v1256: no valid locality implementation')
Path(sys.argv[2]).write_text(source[:start] +
                              'proc_select_rank_locality_v1256:\n' +
                              source[end:])
guard = ('''        trnn    2,0400000
        jrst    kret_one
        hlrz    2,2
        jumpe   2,kret_one
        move    2,PROC_FDCTL_OFFSET(2)
''')
if source.count(guard) != 1:
    raise SystemExit('v1257: shared stable-u-area guard is missing')
Path(sys.argv[2]).with_name('selector-no-guard.s').write_text(
    source.replace(guard, '        hlrz    2,2\n        move    2,PROC_FDCTL_OFFSET(2)\n', 1))

PY

run_case()
{
    name=$1
    expected=$2
    source=$3
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode step --start 1000 --step-limit 300000 --timeout 20 \
        --workdir "$work/$name" --name "$name" \
        --expect "__test_exit=$expected" \
        "$self/daimos-test-crt0-v1.s" "$source" \
        "$self/daimos-sched-resident-tie-v1256.s" \
        > "$work/$name.log" 2>&1 || {
            tail -55 "$work/$name.log" >&2
            return 1
        }
}
run_case resident-locality-v1256 0 "$work/selector.s"
run_case resident-old-v1256 1 "$work/selector-old.s"
run_case resident-no-guard-v1257 7 "$work/selector-no-guard.s"
echo 'v1257: native resident tie, priority, fatal, invalid-uarea and two old mutants PASS'
