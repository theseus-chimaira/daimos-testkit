#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
w=$(mktemp -d "$TMPDIR/dsh-local-native-v134.XXXXXX")
echo "Local native evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/dsh
incs="-I$w -I$lib -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
# Both executor variants must contain the same helper text.
python3 - "$lib/dsh_exec.c" "$base/../experiments/daimos-dsh-executor-local-20261208-v134.c" "$w/local-helper-v134.h" "$lib/dsh_s6.c" "$w/eq.c" <<'PY'
from pathlib import Path
import sys
def helper(p):
 s=Path(p).read_text();a=s.index('/* Four explicit locals per function frame');b=s.index('static int\ndsh_exec_function(',a);return s[a:b]
h=helper(sys.argv[1]);assert h==helper(sys.argv[2]);Path(sys.argv[3]).write_text(h)
s=Path(sys.argv[4]).read_text();a=s.index('int\ndsh_s6_eq_text(');b=s.index('\n#ifndef DSH_NATIVE_S6',a);Path(sys.argv[5]).write_text('#include "dsh.h"\n'+s[a:b])
PY
for c in gcc kcc; do
 if [ "$c" = gcc ]; then cc=pdp10-dec-none-gcc; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
 "$cc" $flags $incs -S "$base/daimos-dsh-local-20261208-v134.c" -o "$w/$c.s"
 "$cc" $flags $incs -S "$w/eq.c" -o "$w/$c-eq.s"
 for v in regular compact; do
  if [ "$v" = regular ]; then var=$lib/dsh_var_pdp6.s; else var=$base/../experiments/daimos-dsh-var-local-20261208-v134.s; fi
  for e in simh aap; do
   p10run --machine pdp6 --emulator "$e" --mode deposit --exec-mode step --step-limit 15000000 --start 1000 --timeout 90 --workdir "$w/$c-$v-$e" --name dsh_local_v134 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/$c.s" "$w/$c-eq.s" "$var" "$lib/dsh_s6_pdp6_v20.s" > "$w/$c-$v-$e.log" 2>&1 || { tail -25 "$w/$c-$v-$e.log"; exit 1; }
   echo "$c $v $e local descriptor and full-table test PASS"
  done
 done
done
