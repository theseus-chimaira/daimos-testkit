#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-glob-speed-v78.XXXXXX")
echo "Wildcard speed evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$1" "$2" "$w" <<'PY'
from pathlib import Path
import sys
old,new,w=map(Path,sys.argv[1:])
for src,name in [(old,'old'),(new,'new')]:
    s=src.read_text(); a=s.index('static int\ndsh_wild_match('); b=s.index('#define DSH_ARGV_LOCAL_WORDS',a)
    t=s[a:b]
    t=t.replace('static int\n','int\n',1).replace('dsh_wild_match(','bench_match(',1)
    (w/(name+'.c')).write_text('#include "dsh.h"\n#include "dsh_parse.h"\n'+t)
PY
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for v in old new; do "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$w/$v.c" -o "$w/$v.s"; done
for v in old new; do
    flag=''
    [ "$v" != old ] || flag=-DOLD_MATCH
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $flag $incs -S "$base/daimos-dsh-glob-range-speed-20261207-v78.c" -o "$w/caller-$v.s"
    p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/$v" --name glob_speed_v78 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/caller-$v.s" "$w/$v.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$v.log" 2>&1 || { tail -30 "$w/$v.log"; exit 1; }
    printf '%s ' "$v"
    awk '/^P10RUN_STOP_V1 HALT /{print $4}' "$w/$v/glob_speed_v78.report.txt"
done
