#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-glob-test-v78.XXXXXX")
echo "Wildcard differential evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$1" "$2" "$w" <<'PY'
from pathlib import Path
import sys
old,new,w=map(Path,sys.argv[1:])
for src,name in [(old,'old'),(new,'new')]:
    s=src.read_text(); a=s.index('static int\ndsh_wild_match('); b=s.index('#define DSH_ARGV_LOCAL_WORDS',a)
    t=s[a:b].replace('static int\n','int\n',1).replace('dsh_wild_match(',name+'_match(',1)
    (w/(name+'.c')).write_text('#include "dsh.h"\n#include "dsh_parse.h"\n'+t)
PY
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
src="$base/daimos-dsh-glob-range-test-20261207-v78.c"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -DHOST_TEST -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$src" "$w/old.c" "$w/new.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$w/host"
"$w/host"
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for s in "$src" "$w/old.c" "$w/new.c"; do
        "$cc" $flags $incs -S "$s" -o "$w/$compiler-$(basename "$s" .c).s"
    done
    p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/$compiler" --name glob_v78 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler-"*.s "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler.log" 2>&1 || { tail -30 "$w/$compiler.log"; exit 1; }
    echo "$compiler SIMH: 548 comparisons PASS"
done
