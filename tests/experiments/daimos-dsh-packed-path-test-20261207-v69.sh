#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-packed-path-test-v69.XXXXXX")
echo "Packed path test evidence: $w"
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
s=a[a.index('#define DSH_ARGV_LOCAL_WORDS'):a.index('static int\ndsh_alias_expand(')]
s=extract(a,'dsh_copy_range')+extract(a,'dsh_alias_find')+'\n'+s
for name in ('make_path','path_join','has_wild','alias_expand'):
    f='dsh_'+name
    s+=extract(a,f).replace(f+'(', 'ref_'+name+'(')+extract(b,f)
(w/'packed-functions-v69.inc').write_text(s)
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-packed-path-test-20261207-v69.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$w/host"
"$w/host"
