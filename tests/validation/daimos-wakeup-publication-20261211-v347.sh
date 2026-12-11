#!/bin/sh
# Extract exact queue/wait/wakeup source, replay both known interleavings.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
[ "$#" -eq 3 ] || exit 2
old=$1; new=$2; work=$3
mkdir -p "$work"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$old" "$new" "$work" <<'PY'
import sys
from pathlib import Path
old,new,work=map(Path,sys.argv[1:])
for name,source in [('control',old),('candidate',new)]:
    s=source.read_text()
    constants='\n'.join(x for x in s.splitlines() if x.strip().startswith('.equ    PROC_'))
    queue=s[s.index('proc_runq_add:'):s.index('/**\n * @brief Return the stable physical u-area')]
    raced=s[s.index('proc_wait_raced:'):s.index('proc_wait_intr_return:')]
    wake=s[s.index('proc_wakeup_event:'):s.index('; Test-only written-stack high-water.')]
    if name=='control':
        hook='        movem   4,2(2)\n'
    else:
        hook='        coni    0004,0\n'
    assert wake.count(hook)==1
    wake=wake.replace(hook,'        pushj   17,inject_wakeup_v347\n'+hook,1)
    (work/(name+'.s')).write_text('.text\n.globl proc_wait_raced\n.globl proc_wakeup_event\n'+constants+'\n'+queue+raced+wake)
PY
for machine in pdp6 ka10; do
    for name in control candidate; do
        case "$name" in control) result=3;; candidate) result=0;; esac
        "$PDP10_PREFIX/bin/p10run" --machine "$machine" --emulator simh \
            --mode deposit --exec-mode step --start 1000 \
            --step-limit 200000 --timeout 35 --workdir "$work/$machine-$name" \
            --name "wakeup-v347-$machine-$name" --expect "__test_exit=$result" \
            "$self/daimos-test-crt0-v1.s" \
            "$self/daimos-wakeup-publication-20261211-v347.s" "$work/$name.s" \
            > "$work/$machine-$name.log" 2>&1 || {
                tail -45 "$work/$machine-$name.log"; exit 1;
            }
        echo "PASS $machine $name expected-exit=$result"
    done
done
