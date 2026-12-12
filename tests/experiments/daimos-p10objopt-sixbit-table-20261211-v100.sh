#!/bin/sh
# V100: exercise actual table consumers and compare V99 using P10PERF.
set -eu
: "${PDP10_PREFIX:?}" "${V100_WORK:?}" "${V99_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation=$base/../validation
lib=$DAIMOS_REPO/userland/libc
w=$V100_WORK/native
mkdir "$w"
incs="-I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for fixture in range uint; do
 case $fixture in range) ver=20261207-v71; macro=S6_RANGE_CURATED; stem=s6_find-v1;; uint) ver=20261207-v74; macro=S6_UINT_CURATED; stem=s6_uint-v1;; esac
 "$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -D"$macro" $incs -S "$validation/daimos-libc-s6-$fixture-$ver.c" -o "$w/$fixture.s"
 for cpu in pdp6 ka10; do
  set -- "$V100_WORK/$stem-modular-rh-v99-table-v100.s" "$V100_WORK/sixbit-table-v100.s"
  if [ "$fixture" = range ]; then set -- "$@" "$lib/s6_slice-v1.s"; fi
  p10run --machine "$cpu" --mode deposit --exec-mode go --step-limit 150000000 --timeout 90 --workdir "$w/$fixture-$cpu" --name "table-v100-$fixture-$cpu" --expect __test_exit=0 "$validation/daimos-test-crt0-v1.s" "$w/$fixture.s" "$@"
 done
 done
# Keep the entire V99 oracle, including its independent expected shifts.
python3 - "$V100_WORK" "$V99_WORK" "$w" <<'PY'
import pathlib,sys
root,old,w=map(pathlib.Path,sys.argv[1:]);s=(old/'native/shift-multiply.s').read_text();src=(root/'27-literal-v72-multiply-v99-table-v100.s').read_text();append=src.split('dsh_basic_append:\n',1)[1].split('\tiorm 1,',1)[0].split('\tsubi 1,040\n',1)[1];erase=src.split('dsh_basic_key:\n',1)[1].split('\tandcam 4,',1)[0].split('\tdivi 2,6\n',1)[1];assert append=='\tlsh 1,@p10sixbit_position_v100(5)\n';assert erase=='\tmovei 4,077\n\tlsh 4,@p10sixbit_position_v100(3)\n';s=s.replace('\timuli 5,0777772\n\tlsh 1,036(5)\n',append).replace('\timuli 3,0777772\n\tmovei 4,077\n\tlsh 4,036(3)\n',erase);(w/'shift-table.s').write_text(s)
PY
for cpu in pdp6 ka10; do
 p10run --machine "$cpu" --mode deposit --exec-mode step --step-limit 200000 --timeout 30 --workdir "$w/shift-$cpu" --name "table-v100-shift-$cpu" --expect __test_exit=0 "$validation/daimos-test-crt0-v1.s" "$w/shift-table.s" "$V100_WORK/sixbit-table-v100.s"
done
# AAP model time for the same workload and identical checks. No hardware
# wall-clock claim; p10perf reads the successful native reports.
for variant in shift-add multiply table; do
 case $variant in table) set -- "$w/shift-table.s" "$V100_WORK/sixbit-table-v100.s";; *) set -- "$V99_WORK/native/shift-$variant.s";; esac
 P10PERF_AAP_V3=1 p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 200000 --timeout 90 --workdir "$w/perf-$variant" --name "table-v100-perf-$variant" --expect __test_exit=0 "$validation/daimos-test-crt0-v1.s" "$@"
 p10perf report --json "$w/perf-$variant/table-v100-perf-$variant.report.txt" > "$w/perf-$variant.json"
done
