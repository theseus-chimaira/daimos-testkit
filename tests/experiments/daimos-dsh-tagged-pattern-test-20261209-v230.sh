#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${1:?baseline executor}" "${2:?candidate executor}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-tagged-test-v230.XXXXXX")
echo "V230 differential evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$1" "$2" "$w" <<'PY'
from pathlib import Path
import sys
a,b,w=map(Path,sys.argv[1:])
s=a.read_text()
i=s.index('static int\ndsh_wild_match(')
j=s.index('#define DSH_ARGV_LOCAL_WORDS',i)
t=s[i:j].replace('static int\n','int\n',1).replace('dsh_wild_match(','old_match(',1)
header='#include "dsh.h"\n#include "dsh_parse.h"\n'
(w/'old.c').write_text(header+t)
s=b.read_text()
i=s.index('/* Tag only active wildcards.')
j=s.index('#define DSH_ARGV_LOCAL_WORDS',i)
t=s[i:j]
name='dsh_wild_match' if 'struct dsh_pattern_v230 {' in t else 'dsh_wild_match_v230'
t=t.replace('static int\n'+name+'(', 'int\nnew_match(',1)
(w/'new.c').write_text(header+t)
PY
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
src="$base/daimos-dsh-tagged-pattern-test-20261209-v230.c"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -DHOST_TEST -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$src" "$w/old.c" "$w/new.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$w/host"
"$w/host"
for s in "$src" "$w/old.c" "$w/new.c"; do
 "$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$s" -o "$w/gcc-$(basename "$s" .c).s"
done
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/gcc" --name glob_v230 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/gcc-"*.s "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/gcc.log" 2>&1 || { tail -30 "$w/gcc.log"; exit 1; }
echo "GCC SIMH: 612 comparisons PASS"
