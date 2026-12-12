#!/bin/sh
# Exercise actual reviewed V112 comparison sequences, both successors.
set -eu
: "${PDP10_PREFIX:?}"
[ "$#" -eq 2 ] || { echo "usage: $0 reference.s candidate.s" >&2; exit 2; }
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/p10objopt-one-compare-test-v112.XXXXXX")
echo "V112 compare evidence: $work"
python3 - "$1" "$2" "$work" <<'PY'
import sys
from pathlib import Path
ref, cand, work = map(Path, sys.argv[1:])
tail = ['tdza 4,4','movei 4,1','movei 7,013','came 010,7',
        'tdza 3,3','movei 3,1']
for src,name,prefix in [(ref,'reference',['movei 7,015','came 010,7']),
                        (cand,'candidate',['caie 010,015'])]:
    sequence = prefix+tail
    lines = [x.strip() for x in src.read_text().splitlines()]
    hits = [i for i in range(len(lines)) if lines[i:i+len(sequence)]==sequence]
    assert len(hits)==1,(src,hits)
    code = ['.abi native71','.text','.globl main','main:']
    for value,a,b in [('015',1,0),('013',0,1),('0',0,0),('0777777777777',0,0),('1,,15',0,0)]:
        code += [' move 10,['+value+']',' seto 3,',' seto 4,',
                 ' movei 7,077',' pushj 17,compare_v112',
                 ' caie 4,%o'%a,' jrst fail_v112',
                 ' caie 3,%o'%b,' jrst fail_v112',
                 ' caie 7,013',' jrst fail_v112']
    code += [' setz 1,',' popj 17,','compare_v112:']
    code += [' '+x for x in lines[hits[0]:hits[0]+len(sequence)]]
    code += [' popj 17,','fail_v112:',' jrst 4,0','.bss',
             '.globl __test_exit','__test_exit: .block 1']
    (work/(name+'.s')).write_text('\n'.join(code)+'\n')
PY
for name in reference candidate; do
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit \
            --exec-mode step --start 1000 --step-limit 100000 --timeout 20 \
            --workdir "$work/$name-$cpu" --name "one-compare-v112-$name-$cpu" \
            --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" \
            "$work/$name.s"
    done
done
