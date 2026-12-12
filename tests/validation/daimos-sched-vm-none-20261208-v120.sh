#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/sched-vm-none-v120.XXXXXX")
echo "Scheduler evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src=$DAIMOS_REPO/system/kernel/proc/proc_pdp6.s
{
    printf '.text\n.globl proc_sched_resched_select\n'
    sed -n '/^        \.equ    PROC_WORDS,3$/,/^        \.text$/p' "$src"
    sed -n '/^proc_sched_resched_select:$/,/^\/\*\*$/p' "$src" | sed '$d'
    printf '.text\n.globl kret_zero\n.globl kret_one\n.globl kret_neg1\n'
    sed -n '/^kret_zero:$/,/^kret_busy:$/p' "$DAIMOS_REPO/system/kernel/core/ret.s" | sed '$d'
} > "$w/selector.s"
python3 - "$w" <<'PY'
from pathlib import Path
import sys
w=Path(sys.argv[1]);s=(w/'selector.s').read_text()
a='        trnn    3,PROC_FATAL_CLOSE_BIT+PROC_USER_MAP_BIT';assert s.count(a)==1
(w/'no-hold.s').write_text(s.replace(a,'        trnn    3,PROC_FATAL_CLOSE_BIT'))
a='        tlne    3,010000               ; never resume user code without VM\n        jrst    proc_vm_none_bad_v119\n';assert s.count(a)==1
(w/'user-unsafe.s').write_text(s.replace(a,''))
PY
for v in selector no-hold user-unsafe; do
    case $v in selector) expected=0;; no-hold) expected=2;; user-unsafe) expected=3;; esac
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step --start 1000 --step-limit 300000 --timeout 20 --workdir "$w/$v" --name "vm-none-$v-v120" --expect "__test_exit=$expected" "$base/daimos-test-crt0-v1.s" "$w/$v.s" "$base/daimos-sched-vm-none-20261208-v120.s" > "$w/$v.log" 2>&1 || { tail -50 "$w/$v.log"; exit 1; }
done
echo 'VM_NONE admission: normal, RT, ready-once, 18 cases and 2 mutants PASS'
