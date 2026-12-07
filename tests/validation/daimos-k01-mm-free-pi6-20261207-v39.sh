#!/bin/sh
# Real PDP-6 PI state, source-linked free, and negative controls.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-k01-mm-free-pi6-v39.XXXXXX")
echo "MM free v39 evidence: $work"
mm="$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s"
{
    printf '.text\n.globl mm_free\n'
    sed -n '/^mm_delete:$/,/^; int mm_extent_insert/p' "$mm" | sed '$d'
    sed -n '/^mm_find_base:$/,/^; int mm_is_pinned/p' "$mm" | sed '$d'
    sed -n '/^mm_free:$/,/^; int mm_process_transfer_pinned/p' "$mm" | sed '$d'
} > "$work/base.s"
python3 - "$work" <<'PY'
from pathlib import Path
import sys

w = Path(sys.argv[1])
s = (w / 'base.s').read_text()
lock = '        coni    0004,1\n        cono    0004,01002\n'
assert s.count(lock) == 1
s = s.replace(lock, '''        ; A scheduler actor may pin just before exclusion.
        skipn   inject_lock_v39
        jrst    lock_ready_v39
        move    0,[011,,02]
        movem   0,mm_extents+3
lock_ready_v39:
''' + lock, 1)
saved = '        push    17,1                   ; prior PI6 enable state\n'
assert s.count(saved) == 1
s = s.replace(saved, saved + '''        coni    0004,0
        andi    0,0226
        came    0,expected_locked_v39
        aos     pi_bad_v39
''', 1)
assert s.count('mm_delete:\n') == 1
s = s.replace('mm_delete:\n', '''mm_delete:
        ; A scheduler-side pin can only run if PI6 is not excluded.
        skipn   inject_delete_v39
        jrst    delete_ready_v39
        coni    0004,0
        trnn    0,000002
        jrst    delete_ready_v39
        move    0,[011,,02]
        movem   0,mm_extents+3
        aos     injected_v39
delete_ready_v39:
''', 1)
(w / 'production.s').write_text(s)
(w / 'unsafe-global.s').write_text(s.replace(lock, lock.replace('01002', '000400'), 1))
(w / 'unsafe-unlocked.s').write_text(s.replace(lock, lock.replace('cono    0004,01002', 'move    0,0'), 1))
restore = '        trne    2,000002\n        cono    0004,02002\n'
assert s.count(restore) == 1
(w / 'unsafe-restore.s').write_text(s.replace(restore, '        cono    0004,02002\n', 1))
PY
run()
{
    name=$1
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --emulator simh \
        --mode deposit --exec-mode step --start 1000 \
        --step-limit 200000 --timeout 25 --workdir "$work/run-$name" \
        --name "mm-free-pi6-v39-$name" --expect __test_exit=0 \
        "$self/daimos-test-crt0-v1.s" \
        "$self/daimos-k01-mm-free-pi6-20261207-v39.s" "$work/$name.s" \
        > "$work/$name.log" 2>&1
}
run production || { tail -40 "$work/production.log"; exit 1; }
for name in unsafe-global unsafe-unlocked unsafe-restore; do
    if run "$name"; then
        echo "MM free v39: $name unexpectedly passed" >&2
        exit 1
    fi
    grep -q '^FAIL: __test_exit:' "$work/$name.log" || {
        tail -40 "$work/$name.log" >&2
        exit 1
    }
done
echo 'MM free v39: typed refusals, pin race, descriptor shift, PI restore, three mutants PASS'
