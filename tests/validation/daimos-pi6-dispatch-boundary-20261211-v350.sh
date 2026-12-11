#!/bin/sh
# Test actual scheduler/clock source with identical native PI6 fixture.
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
for name,root in [('control',old),('candidate',new)]:
    s=(root/'system/kernel/proc/proc_pdp6.s').read_text()
    clk=(root/'system/kernel/drivers/clk_io.s').read_text()
    constants='\n'.join(x for x in s.splitlines() if x.strip().startswith('.equ'))
    slot=s[s.index('proc_slot_ptr:'):s.index('/**\n * @brief Publish intrusive runqueue')]
    request=s[s.index('proc_sched_resched_current:'):s.index('; int proc_wait_child')]
    if name=='control':
        needle='        cono    0004,004002\n        popj    17,'
        assert request.count(needle)==1
        request=request.replace(needle,'        cono    0004,004002\nproc_sched_resume_v350:\n        popj    17,')
    sched=s[s.index('proc_sched_pi_resched:'):s.index('        .globl  proc_sched_restore_selected ; v849 dispatch trace')]
    helper=''
    if name=='candidate':
        helper=s[s.index('proc_sched_exec_allowed_v350:'):s.index('; Service the due timer frontier')]
    # The restored endpoint is a test counter/return, never a fake switch.
    sched += '        jrst proc_sched_restore_selected\n'
    clock=clk[clk.index('clk_pi_service:'):clk.index('/*\n * APR faults')]
    flags=clk[clk.index('        .equ APR_ST_CLOCK'):clk.index('/**\n * @brief PI6 handler entry')]
    (work/(name+'.s')).write_text('.text\n.globl proc_sched_resched_current,proc_sched_resume_v350\n.globl clk_pi_service,clk_pi_kick,clk_pi_tick\n'+constants+'\n'+flags+'.equ PROC_STACK_WATERMARK,0\n'+slot+request+sched+helper+clock)
PY
for machine in pdp6 ka10; do
    for name in control candidate; do
        case "$name" in control) result=37;; candidate) result=0;; esac
        "$PDP10_PREFIX/bin/p10run" --machine "$machine" --emulator simh \
            --mode deposit --exec-mode go --start 1000 \
            --timeout 35 --workdir "$work/$machine-$name" \
            --name "pi6-boundary-v350-$machine-$name" --expect "__test_exit=$result" \
            "$self/daimos-test-crt0-v1.s" \
            "$self/daimos-pi6-dispatch-boundary-20261211-v350.s" "$work/$name.s" \
            > "$work/$machine-$name.log" 2>&1 || {
                tail -45 "$work/$machine-$name.log"; exit 1;
            }
        echo "PASS $machine $name expected-exit=$result"
    done
done
