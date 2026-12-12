#!/bin/sh
# Test actual specialized and original return entries on both processors.
set -eu
: "${PDP10_PREFIX:?}"
[ "$#" -ge 1 ] || { echo "usage: $0 generated-helper.s [descriptor-pool.s ...]" >&2; exit 2; }
helper=$1
shift
case "$helper" in /*) ;; *) helper=$PWD/$helper;; esac
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/p10objopt-native-return-test-v113.XXXXXX")
echo "V113 native evidence: $work"
python3 - "$helper" "$work" <<'PY'
import sys
from pathlib import Path
helper,work=map(Path,sys.argv[1:]);s=helper.read_text()
entries=[(3,'p10frame_pop3_v301',0o234),(3,'p10frame_pop3_ret4_v113',0o567),
         (2,'p10frame_pop2_v301',0o234),(1,'p10frame_pop1_v301',0o234)]
if 'p10frame_pop1_ret4_v113:' in s:
    entries.append((1,'p10frame_pop1_ret4_v113',0o567))
assert all(label+':' in s for _,label,_ in entries)
code=['.abi native71','.text','.globl main','main:']
for i,(n,label,value) in enumerate(entries):
    code+=[' movei 10,0101',' movei 11,0102',' movei 12,0103',' movem 17,saved_sp_v113',
           ' movei 1,0234',' movei 4,0567',f' pushj 17,leaf{i}_v113',f' caie 1,0{value:o}',
           ' jrst fail_v113',' came 17,saved_sp_v113',' jrst fail_v113',
           ' caie 4,0567',' jrst fail_v113']
    for r,val in [(8,0o101),(9,0o102),(10,0o103)]:
        code += [f' caie {r:o},0{val:o}',' jrst fail_v113']
code+=[' setz 1,',' popj 17,']
for i,(n,label,_) in enumerate(entries):
    code += [f'leaf{i}_v113:']+ [f' push 17,{r:o}' for r in range(8,8+n)]
    code += [f' setz {r:o},' for r in range(8,8+n)]+[' jrst '+label]
code += ['fail_v113:',' jrst 4,0','.bss','.globl __test_exit','__test_exit: .block 1','saved_sp_v113: .block 1']
(work/'test.s').write_text('\n'.join(code)+'\n')
PY
for cpu in pdp6 ka10; do
    "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
        --start 1000 --step-limit 100000 --timeout 20 --workdir "$work/$cpu" \
        --name "native-return-v113-$cpu" --expect __test_exit=0 \
        "$base/../validation/daimos-test-crt0-v1.s" "$work/test.s" "$helper" "$@"
done
