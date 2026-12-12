#!/bin/sh
# Execute the actual changed MAKE address-construction fragment, not a
# substitute implementation. No stack access while SP is a test value.
set -eu
: "${V103_WORK:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
w=$V103_WORK/native-site
mkdir "$w"
python3 - "$V103_WORK" "$w" <<'PY'
import pathlib,sys
root,out=map(pathlib.Path,sys.argv[1:])
half=(1<<18)-1
sequences={
 'baseline':['movei 4,0777754(017)','move 1,4','tlo 1,0331100'],
 'candidate':['movei 1,0777754(017)','tlo 1,0331100']
}
values=(0,1,half,0o777777000000,0o777777777777,
        0o400001777776,0o123456004000)
for tag,expected in sequences.items():
    text=(root/tag/'make.s').read_text().splitlines()
    matches=[i for i in range(len(text)-len(expected)+1)
             if [x.strip() for x in text[i:i+len(expected)]]==expected
             and text[i-1].strip()=='jumpe 015,%L430']
    assert len(matches)==1,(tag,matches)
    start=matches[0]
    actual=text[start:start+len(expected)]
    lines=['.abi native71','.text','.globl main','main:',
           ' movem 17,saved_sp_v103']
    literal=lambda v:'[0%o]'%v
    sentinel=0o123456701234
    for sp in values:
        ea=(sp+0o777754)&half
        want=ea|(0o331100<<18)
        ac4=ea if tag=='baseline' else sentinel
        lines+=[' move 17,'+literal(sp),' move 4,'+literal(sentinel),
                ' move 2,'+literal(sentinel),' move 3,'+literal(sentinel)]
        lines+=actual
        for ac,value in ((1,want),(2,sentinel),(3,sentinel),(4,ac4),(0o17,sp)):
            lines+=[' came %o,%s'%(ac,literal(value)),' jrst fail_v103']
    lines+=[' move 17,saved_sp_v103',' setz 1,',' popj 17,',
            'fail_v103:',' move 17,saved_sp_v103',' movei 1,1',' popj 17,',
            '.bss','.globl __test_exit','__test_exit: .block 1',
            'saved_sp_v103: .block 1']
    (out/(tag+'.s')).write_text('\n'.join(lines)+'\n')
PY
for tag in baseline candidate; do
 for cpu in pdp6 ka10; do
  p10run --machine "$cpu" --mode deposit --exec-mode go --step-limit 2000000 --timeout 45 --workdir "$w/$tag-$cpu" --name "p10objopt-v103-site-$tag-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$tag.s"
 done
done
