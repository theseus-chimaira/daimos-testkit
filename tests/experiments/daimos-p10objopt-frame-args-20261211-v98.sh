#!/bin/sh
# Test actual V98 helper sources with the existing native test runner.
set -eu
: "${PDP10_PREFIX:?}" "${V98_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
w=$V98_WORK/native
mkdir "$w"
python3 - "$w" <<'PY'
import pathlib,sys
w=pathlib.Path(sys.argv[1])
for name,shapes in [('dsh',[(2,1,0o11,0o10),(3,2,0o10,0o12)]),('xargs',[(2,1,0o10,0o11)])]:
 lines=['.abi native71','.text','.globl main','main:']
 for k,i,a,b in shapes:
  lines += [' movei 10,0101',' movei 11,0102',' movei 12,0103',' movem 17,saved_sp_v98',' movei 1,0234',' movei 2,0567',f' pushj 17,leaf_{i}_v98',' came 17,saved_sp_v98',' jrst fail_v98']
  for reg,val in [(0o10,0o101),(0o11,0o102),(0o12,0o103)]:lines += [f' caie {reg:o},0{val:o}',' jrst fail_v98']
 lines+=[' setz 1,',' popj 17,']
 for k,i,a,b in shapes:
  lines += [f'leaf_{i}_v98:',f' jsp 7,p10frame_push{k}_v301_args{i}_v98']
  for reg,val in [(a,0o234),(b,0o567),(1,0o234),(2,0o567)]:lines += [f' caie {reg:o},0{val:o}',' jrst fail_v98']
  # Inspect exact stack-save order; POP helper must restore all registers.
  for j in range(k):lines += [f' move 3,{j-k+1}(17)',f' caie 3,0{0o101+j:o}',' jrst fail_v98']
  lines += [f' jrst p10frame_pop{k}_v301']
 lines+=['fail_v98:',' jrst 4,0','.bss','.globl __test_exit','__test_exit: .block 1','saved_sp_v98: .block 1']
 (w/(name+'.s')).write_text('\n'.join(lines)+'\n')
PY
for name in dsh xargs; do
 case $name in dsh) h=$V98_WORK/dsh/3/30-p10frame_small_v301-v98.s;; xargs) h=$V98_WORK/xargs/1/03-frame-small-v88-v98.s;; esac
 for cpu in pdp6 ka10; do
  "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$name-$cpu" --name "frame-args-v98-$name-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$name.s" "$h"
 done
done
