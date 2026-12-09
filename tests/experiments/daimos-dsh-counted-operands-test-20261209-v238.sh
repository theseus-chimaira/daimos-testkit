#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-counted-test-v238.XXXXXX")
echo "V238 evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
d=$DAIMOS_REPO/userland/dsh
lib=$DAIMOS_REPO/userland/libc
python3 - "$d" "$w" <<'PY'
from pathlib import Path
import sys
d,w=map(Path,sys.argv[1:])
s=(d/'dsh_exec.c').read_text()
i=s.index('#define DSH_LOCAL_MAX')
j=s.index('static int\ndsh_exec_function(',i)
t=s[i:j]
s=(d/'dsh_s6.c').read_text()
i=s.index('int\ndsh_s6_eq_text(')
j=s.index('#ifndef DSH_NATIVE_S6',i)
t+=s[i:j]
i=s.index('int\ndsh_charclass_v234(')
j=s.index('\n}',i)+2
t+=s[i:j]
(w/'local-v238.inc').write_text(t+'\n')
PY
incs="-I$w -I$d -I$lib -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-counted-operands-test-20261209-v238.c" -o "$w/test.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/simh" --name local_v238 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/test.s" "$d/dsh_var_pdp6.s" "$d/dsh_s6_pdp6_v20.s" > "$w/simh.log" 2>&1 || { tail -30 "$w/simh.log"; exit 1; }
echo "V238 SIMH: 194 name checks, LOCAL ownership/refusal/nesting and OPTIND, original descriptor tests PASS"
