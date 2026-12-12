#!/bin/sh
# v897: compile actual proc.c line reset/checked reset against actual PDP-6 MM.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-tty-actual-mm-v897.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
# Test the production assembly leaf when present. Keep the existing
# C-reference path for historical checkouts and negative controls.
if test -f "$DAIMOS_REPO/system/kernel/proc/proc_resident_v20261210_1.s"; then
    python3 - "$DAIMOS_REPO/system/kernel/proc/proc_resident_v20261210_1.s" "$work/tty.s" <<'PYASM'
from pathlib import Path
import os
import sys
s=Path(sys.argv[1]).read_text()
a=s.index('proc_tty_line_reset:\n')
b=s.index('; Reject invalid tty/mode',a)
frag=s[a:b]
negative=os.environ.get('DAIMOS_V1093_NEGATIVE','')
if negative == 'collapse':
    frag=frag.replace('jumpn   1,tty_reset_return_v20261210_1',
        'jumpe   1,tty_reset_success_test_v1093\n        seto    1,\n        jrst    tty_reset_return_v20261210_1\ntty_reset_success_test_v1093:',1)
elif negative == 'premature':
    frag=frag.replace('jumpn   1,tty_reset_return_v20261210_1',
        'push    17,1',1)
    frag=frag.replace('movei   1,0\ntty_reset_return_v20261210_1:',
        'pop     17,1\ntty_reset_return_v20261210_1:',1)
else:
    assert not negative
Path(sys.argv[2]).write_text('.text\n.globl proc_tty_line_reset\n.globl proc_tty_line_try_reset_v897\n'+frag)
PYASM
else
python3 - "$DAIMOS_REPO/system/kernel/proc/proc.c" "$work/tty.c" <<'PY'
from pathlib import Path
import os
import sys
s=Path(sys.argv[1]).read_text()
start=s.index('void\nproc_tty_line_reset(')
end=s.index('/** Change TTY input mode',start)
frag=s[start:end]
assert 'proc_tty_line_try_reset_v897' in frag
negative=os.environ.get('DAIMOS_V1093_NEGATIVE','')
if negative == 'collapse':
    assert frag.count('return rc;') == 1
    frag=frag.replace('return rc;', 'return -1;', 1)
elif negative == 'premature':
    old='''        if (rc != MM_OK)
                return rc;
        proc_tty_line_base_set(tty, 0UL);'''
    new='''        proc_tty_line_base_set(tty, 0UL);
        if (rc != MM_OK)
                return rc;'''
    assert frag.count(old) == 1
    frag=frag.replace(old, new, 1)
else:
    assert not negative, 'unsupported v1093 negative mutation'
Path(sys.argv[2]).write_text('''#include "proc.h"
#include "mm.h"
#define PROC_TTY_LINE_MM_OWNER_BASE 02000U
extern kword_t proc_tty_line_base_get(unsigned int tty);
extern void proc_tty_line_base_set(unsigned int tty, kword_t base);
'''+frag)
PY
incs=""
for d in boot core drivers fs ipc mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$d"
done
# shellcheck disable=SC2086
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=c99 -Os $incs \
    -S "$work/tty.c" -o "$work/tty.s"
fi
{
    printf '.text\n.globl mm_free\n.globl mm_unpin\n'
    printf '.globl proc_tty_line_base_get\n.globl proc_tty_line_base_set\n'
    printf '.equ MM_PIN_FIELD,03770000000\n.equ MM_PIN_ONE,010000000\n'
    sed -n '/^mm_delete:$/,/^; int mm_extent_insert/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^mm_find_base:$/,/^; int mm_is_pinned/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^mm_free:$/,/^; int mm_process_transfer_pinned/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^mm_pin_adjust:$/,/^[[:space:]]*\.bss$/p' \
        "$DAIMOS_REPO/system/kernel/mm/mm_pdp6.s" | sed '$d'
    sed -n '/^proc_tty_line_base_get:$/,/^; int proc_tty_output_route_get/p' \
        "$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s" | sed '$d'
} > "$work/leaf.s"
printf '.text\n' >> "$work/leaf.s"
sed -n '/^        \.globl mach_pi_disable$/,$p' \
    "$DAIMOS_REPO/system/kernel/core/kcore_pi_pdp6.s" >> "$work/leaf.s"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --start 1000 --step-limit 190000 --timeout 25 \
    --workdir "$work/run" --name tty-actual-mm-v897 --expect __test_exit=0 \
    "$self/daimos-test-crt0-v1.s" "$work/tty.s" "$work/leaf.s" "$DAIMOS_REPO/system/kernel/core/ret.s" \
    "$self/daimos-tty-actual-mm-v897.s" > "$work/log" 2>&1 || {
        tail -70 "$work/log" >&2
        exit 1
    }
echo 'v1093/v897: real resident TTY reset distinguishes MM_BUSY -5 from owner/missing MM_INVAL -4; exact retry/free PASS'
