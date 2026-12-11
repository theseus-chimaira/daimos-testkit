#!/bin/sh
# Extract actual source bodies and replay the same nested insertion.
# The hook is outside the protected publication window.
set -eu
: "${PDP10_PREFIX:?}" "${TMPDIR:?}"
[ "$#" -eq 3 ] || exit 2
old=$1; new=$2; work=$3
mkdir -p "$work"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$old" "$new" "$work" <<'PY'
from pathlib import Path
import sys
a,b,w=map(Path,sys.argv[1:])
for name,p in [('control',a),('candidate',b)]:
    s=p.read_text()
    i=s.index('proc_runq_add:')
    j=s.index('/**\n * @brief Return the stable physical u-area',i)
    body=s[i:j]
    if name=='control':
        old='proc_runq_remove_head:\n'
    else:
        old='proc_runq_remove_found:\n        imuli   5,3\n        add     5,proc_table\n'
    assert body.count(old)==1
    body=body.replace(old,old+'        pushj   17,inject_remove_v345\n',1)
    (w/(name+'.s')).write_text(
        '.text\n.globl proc_runq_add\n.globl proc_runq_remove\n'+
        '\n'.join(x for x in s.splitlines() if x.strip().startswith('.equ    PROC_'))+'\n'+body)
PY
for machine in pdp6 ka10; do
    for name in control candidate; do
        case "$name" in control) result=1;; candidate) result=0;; esac
        "$PDP10_PREFIX/bin/p10run" --machine "$machine" --emulator simh \
            --mode deposit --exec-mode step --start 1000 \
            --step-limit 200000 --timeout 35 --workdir "$work/$machine-$name" \
            --name "runq-v345-$machine-$name" --expect "__test_exit=$result" \
            "$self/daimos-test-crt0-v1.s" \
            "$self/daimos-runq-interleave-20261211-v345.s" "$work/$name.s" \
            > "$work/$machine-$name.log" 2>&1 || {
                tail -35 "$work/$machine-$name.log"; exit 1;
            }
        echo "PASS $machine $name expected-exit=$result"
    done
done
