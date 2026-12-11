#!/bin/sh
# Same real PI5 requests at the unlink boundary of both source versions.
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
    queue=s[s.index('proc_slot_ptr:'):s.index('/**\n * @brief Return the stable physical u-area')]
    timer=s[s.index('proc_sleep_user_v130:'):s.index('/**\n * @brief Sleep on a kernel event')]
    wait=s[s.index('proc_wait_intr_return:'):s.index('/**\n * @brief Wake every process')]
    hook='proc_runq_remove_found:\n        imuli   5,3\n        add     5,proc_table\n'
    assert queue.count(hook)==1
    queue=queue.replace(hook,hook+'        pushj   17,inject_before_v349\n')
    hook='        pushj   17,proc_runq_remove\n' if name=='control' else '        pushj   17,proc_runq_sleep_v348\n'
    assert timer.count(hook)==wait.count(hook)==1
    timer=timer.replace(hook,hook+'        pushj   17,inject_after_v349\n')
    wait=wait.replace(hook,hook+'        pushj   17,inject_after_v349\n')
    (work/(name+'.s')).write_text('.text\n.globl proc_wait_child\n.globl proc_sleep_ticks\n.globl proc_sleep_user_v130\n'+constants+'\n'+queue+timer+wait)
PY
for machine in pdp6 ka10; do
    for name in control candidate; do
        case "$name" in control) result=17;; candidate) result=0;; esac
        "$PDP10_PREFIX/bin/p10run" --machine "$machine" --emulator simh \
            --mode deposit --exec-mode go --start 1000 \
            --timeout 35 --workdir "$work/$machine-$name" \
            --name "child-timer-v349-$machine-$name" --expect "__test_exit=$result" \
            "$self/daimos-test-crt0-v1.s" \
            "$self/daimos-child-timer-publication-20261211-v349.s" "$work/$name.s" \
            > "$work/$machine-$name.log" 2>&1 || {
                tail -45 "$work/$machine-$name.log"; exit 1;
            }
        echo "PASS $machine $name expected-exit=$result"
    done
done
