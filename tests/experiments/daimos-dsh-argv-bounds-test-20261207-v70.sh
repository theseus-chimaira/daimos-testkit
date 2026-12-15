#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-argv-bounds-test-v70.XXXXXX")
echo "Argv bounds test evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$1" "$2" "$w" <<'PY'
from pathlib import Path
import sys
a,b,w=map(Path,sys.argv[1:])
a,b=a.read_text(),b.read_text()
def extract(s,name):
    x=s.index('\n'+name+'(')
    x=s.rindex('\nstatic ',0,x)
    y=s.index('\n}',x)+2
    return s[x:y]
def arena(s):
    return s[s.index('#define DSH_ARGV_LOCAL_WORDS'):s.index('static int\ndsh_has_wild(')]
old=arena(a)
for name in ('argv','argv_init','argv_store','argv_insert','argv_erase','alias_expand'):
    old=old.replace('dsh_'+name,'ref_'+name)
(w/'argv-functions-v70.inc').write_text(extract(a,'dsh_alias_find')+'\n'+old+'\n'+arena(b))
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -Wno-sign-compare -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-argv-bounds-test-20261207-v70.c" "$s6_test_source" -o "$w/host"
"$w/host"
