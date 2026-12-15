#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-local-native.XXXXXX")
echo "Local native evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/dsh
incs="-I$w -I$lib -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
# Extract the actual private helpers, without a duplicate implementation.
python3 - "$lib" "$w" <<'PY'
from pathlib import Path
import sys
src,w=map(Path,sys.argv[1:])
s=(src/'dsh_exec.c').read_text()
a=s.index('/* Four explicit locals per function frame')
z=s.index('static int\ndsh_exec_function(',a)
opt=next(x for x in s.splitlines() if x.startswith('static const kword_t dsh_word_optind[]'))
(w/'local-helper.h').write_text(opt+'\n'+s[a:z])
s=(src/'dsh_env.c').read_text()
a=s.index('int\ndsh_name_char(');z=s.index('\n}',a)+2
t=(src/'dsh_s6.c').read_text()
x=t.index('int\ndsh_charclass(');y=t.index('\n}',x)+2
(w/'name.c').write_text('#include "dsh.h"\n'+s[a:z]+'\n'+t[x:y]+'\n')
PY
cc=pdp10-dec-none-gcc
flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
"$cc" $flags $incs -S "$base/daimos-dsh-local.c" -o "$w/local.s"
"$cc" $flags $incs -S "$w/name.c" -o "$w/name.s"
"$cc" $flags $incs -S "$lib/dsh_s6_text.c" -o "$w/eq.s"
for e in simh aap; do
    p10run --machine pdp6 --emulator "$e" --mode deposit --exec-mode step --step-limit 15000000 --start 1000 --timeout 90 --workdir "$w/$e" --name dsh_local --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/local.s" "$w/name.s" "$w/eq.s" "$lib/dsh_var_pdp6.s" "$lib/dsh_s6_pdp6.s" "$lib/dsh_s6_copy.s" >"$w/$e.log" 2>&1 || { tail -25 "$w/$e.log"; exit 1; }
    echo "GCC $e local descriptor and full-table test PASS"
done
