#!/bin/sh
# Compare the actual V70 and V74 wrappers with identical caller workloads.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-libc-uint-speed-v74.XXXXXX")
echo "SIXBIT numeric speed evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libc"
incs="-I$lib -I$PDP10_PREFIX/include -I$DAIMOS_REPO/userland/dsh"
for d in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$d"
done
python3 - "$1" "$2" "$w" <<'PY'
from pathlib import Path
import sys
old,new,w=map(Path,sys.argv[1:])
for src,name in ((old,'control'),(new,'native')):
    s=src.read_text()
    a=s.index('static int\ndsh_parse_octal(')
    b=s.index('static int\ndsh_builtin_source(',a)
    # Keep both as external entries so the caller is identical.
    s=s[a:b].replace('static int\n','int\n')
    (w/(name+'.c')).write_text('#include "dsh.h"\n'+s)
PY
for version in control native; do
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$w/$version.c" -o "$w/$version.s"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-libc-uint-speed-20261207-v74.c" -o "$w/caller.s"
for version in control native; do
    p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/$version" --name dsh_uint_speed_v74 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/caller.s" "$w/$version.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" "$lib/s6_uint-v1.s" > "$w/$version.log" 2>&1 || { tail -20 "$w/$version.log"; exit 1; }
    printf '%s ' "$version"
    awk '/^P10RUN_STOP_V1 HALT /{print $4}' "$w/$version/dsh_uint_speed_v74.report.txt"
done
