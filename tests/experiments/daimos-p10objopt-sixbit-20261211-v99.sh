#!/bin/sh
# Reuse native V71/V74 libc fixtures and exercise actual generated shifts.
set -eu
: "${PDP10_PREFIX:?}" "${V99_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation=$base/../validation
lib=$DAIMOS_REPO/userland/libc
w=$V99_WORK/native
mkdir "$w"
incs="-I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for fixture in range uint; do
 case $fixture in range) ver=20261207-v71; macro=S6_RANGE_CURATED; stem=s6_find-v1;; uint) ver=20261207-v74; macro=S6_UINT_CURATED; stem=s6_uint-v1;; esac
 for cpu in pdp6 ka10; do
  "$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -D"$macro" $incs -S "$validation/daimos-libc-s6-$fixture-$ver.c" -o "$w/$fixture-$cpu.s"
  for variant in exact-full modular-rh; do
   set -- "$V99_WORK/$stem/$stem-$variant-v99.s"
   if [ "$fixture" = range ]; then set -- "$@" "$lib/s6_slice-v1.s"; fi
   p10run --machine "$cpu" --mode deposit --exec-mode go --step-limit 150000000 --timeout 90 --workdir "$w/$fixture-$cpu-$variant" --name "sixbit-v99-$fixture-$cpu-$variant" --expect __test_exit=0 "$validation/daimos-test-crt0-v1.s" "$w/$fixture-$cpu.s" "$@"
  done
 done
done
# Test all 6 positions and 64 digits using actual emitted shift sequences.
python3 - "$V99_WORK" "$w" <<'PY'
import pathlib,sys,re
root,w=map(pathlib.Path,sys.argv[1:]); mask=(1<<36)-1
for variant in ('shift-add','multiply'):
 src=(root/'27-literal-v72'/f'27-literal-v72-{variant}-v99.s').read_text();append=src.split('dsh_basic_append:\n',1)[1].split('\tiorm 1,',1)[0].split('\tsubi 1,040\n',1)[1];erase=src.split('dsh_basic_key:\n',1)[1].split('\tandcam 4,',1)[0].split('\tdivi 2,6\n',1)[1];assert append and erase
 lines=['.abi native71','.text','.globl main','main:',' movei 10,0','digit_v99:',' movei 11,0','position_v99:',' move 1,10',' move 5,11',' pushj 17,append_v99',' move 2,11',' imuli 2,6',' movei 3,036',' sub 3,2',' move 2,10',' lsh 2,0(3)',' came 1,2',' jrst fail_v99',' move 3,11',' pushj 17,erase_v99',' move 2,11',' imuli 2,6',' movei 3,036',' sub 3,2',' movei 2,077',' lsh 2,0(3)',' came 4,2',' jrst fail_v99',' aoj 11,',' caige 11,6',' jrst position_v99',' aoj 10,',' caige 10,0100',' jrst digit_v99',' setz 1,',' popj 17,','fail_v99:',' movei 1,1',' popj 17,','append_v99:',append.rstrip(),' popj 17,','erase_v99:',erase.rstrip(),' popj 17,','.bss','.globl __test_exit','__test_exit: .block 1'];(w/f'shift-{variant}.s').write_text('\n'.join(lines)+'\n')
PY
for variant in shift-add multiply; do
 for cpu in pdp6 ka10; do
  p10run --machine "$cpu" --mode deposit --exec-mode step --step-limit 200000 --timeout 30 --workdir "$w/shift-$cpu-$variant" --name "sixbit-v99-shift-$cpu-$variant" --expect __test_exit=0 "$validation/daimos-test-crt0-v1.s" "$w/shift-$variant.s"
 done
done
