#!/bin/sh
# Focused regression of actual V89 selected pool sources and the trimmed
# XARGS frame helper. Reuse V68 parser and V132 native frame caller.
set -eu
: "${PDP10_PREFIX:?}" "${V89_WORK:?}" "${V88_WORK:?}" "${DAIMOS_REPO:?}" "${V89_RESEARCH:?}" "${V301_SOURCE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k=${PDP10_TESTKIT:-$HOME/git/pdp10-testkit}
w=$V89_WORK/native
mkdir "$w"
# Check the actual emitted values against the original octal literal form.
python3 - "$V89_RESEARCH/data/best-v89.tsv" "$V89_WORK" "$w" <<'PY'
import csv,pathlib,re,sys
best,work,d=map(pathlib.Path,sys.argv[1:]);rows=list(csv.DictReader(best.open(),delimiter='\t'))
with (d/'pools.tsv').open('w') as f:
 for r in rows:
  if r['variant']!='pool':continue
  name=r['domain'];pool=work/'variants'/name/r['family']/'frame-descriptors-v89.s';symbols=re.findall(r'^p10frame_literal_([0-7]+)_v89:$',pool.read_text(),re.M);assert symbols
  src=d/(name+'.s');lines=['.text','.globl main','main:']
  for n in symbols:lines.extend([f' move 3,p10frame_literal_{n}_v89',f' came 3,[{n},,{n}]',' jrst fail_v89'])
  lines.extend([' setz 1,',' popj 17,','fail_v89:',' movei 1,1',' popj 17,','.bss','.globl __test_exit','__test_exit: .block 1']);src.write_text('\n'.join(lines)+'\n');f.write(f'{name}\t{pool}\t{src}\n')
PY
while IFS="$(printf '\t')" read -r n pool src; do
 for cpu in pdp6 ka10; do
  "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$n-$cpu" --name "pool-v89-$n-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$src" "$pool"
 done
done < "$w/pools.tsv"
# Existing V68 parser fixture, actual pooled DLINK parser and helper bodies.
lib=$DAIMOS_REPO/userland/libc
incs="-I$DAIMOS_REPO/userland/toolchain -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-p10super-dobj-parse-20261211-v68.c" -o "$w/parser.s"
d=$V89_WORK/variants/alternatives-dlink/both-small
h=$V88_WORK/variants/alternatives-dlink/both-small
for cpu in pdp6 ka10; do
 "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 12000000 --timeout 60 --workdir "$w/parser-$cpu" --name "parser-v89-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$w/parser.s" "$d/pooled-06-dobj-read-v81-v88.s" "$d/frame-descriptors-v89.s" "$h/frame-large-v88.s" "$h/frame-small-v88.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"
done
# Existing V132 caller, the Os V301 shapes, actual XARGS retained helper.
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -march=pdp6 -mcpu=pdp6 -Os -S "$k/tests/semantic/regression/gcc-pdp6-pop-frame-v132.c" -o "$w/frame-base.s"
python3 - "$w" "$k" "$V301_SOURCE" <<'PY'
import pathlib,runpy,sys
w,k,v=map(pathlib.Path,sys.argv[1:]);sys.dont_write_bytecode=True
(w/'caller.s').write_text(runpy.run_path(str(k/'tools/test-gcc-pdp6-pop-frame-v132.py'))['caller']())
m=runpy.run_path(str(v));s,e=m['rewrite']((w/'frame-base.s').read_text(),'all');assert {('push',i) for i in (1,2,3)}.issubset({(r[4],r[5]) for r in e});(w/'frame-shared.s').write_text(s)
PY
for emu in simh aap; do
 "$PDP10_PREFIX/bin/p10run" --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 1000000 --timeout 40 --workdir "$w/frame-$emu" --name "trimmed-frame-v89-$emu" --expect __test_exit=0 --expect fail_id=0 "$k/support/crt0-upstream-v1.s" "$w/caller.s" "$w/frame-shared.s" "$V89_WORK/variants/census-xargs/small/frame-small-v88.s"
done
