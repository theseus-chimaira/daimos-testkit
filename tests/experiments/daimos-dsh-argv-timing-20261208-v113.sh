#!/bin/sh
# Compare the same native arena operations and same logical oracle.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
w=$(mktemp -d "$TMPDIR/dsh-argv-timing-v113.XXXXXX")
echo "Timing evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
python3 - "$base" "$w" <<'PY'
from pathlib import Path
import sys
base,w=map(Path,sys.argv[1:])
h='#include "dsh.h"\n#include "dsh_heap.h"\n'
for v in (109,112):
 s=(base/('daimos-dsh-executor-shared-argv-20261208-v%d.c'%v)).read_text()
 a=s.index('#define DSH_ARGV_LOCAL_WORDS');b=s.index('/* Native arena helpers',a)
 c=s.index('extern int dsh_argv_insert(',b);d=s.index('/* Return the count of inserted unquoted alias words',c)
 (w/('shared%d.c'%v)).write_text(h+s[a:s.index('static void\ndsh_argv_init',a)]+s[c:d].replace('static int\n','int\n').replace('static void\n','void\n'))
 if v==112:(w/'init.c').write_text(h+s[a:b].replace('static void\n','void\n'))
PY
cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
"$cc" $flags $incs -S "$w/init.c" -o "$w/init.s"
for v in 109 112; do "$cc" $flags $incs -S "$w/shared$v.c" -o "$w/shared$v.s"; done
for mode in 0 1 2; do
    for v in old 109 112; do
        if [ "$v" = old ]; then extra=; set --; else extra="-DDSH_SHARED_V$v"; set -- "$w/shared$v.s"; fi
        "$cc" $flags $incs $extra -DDSH_BENCH_MODE="$mode" -S "$base/daimos-dsh-argv-timing-20261208-v113.c" -o "$w/$mode-$v.s"
        p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --start 1000 --timeout 120 --workdir "$w/$mode-$v" --name argv_v113 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$mode-$v.s" "$w/init.s" "$@" "$base/daimos-dsh-argv-native-20261208-v87.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$mode-$v.log" 2>&1 || { tail -30 "$w/$mode-$v.log"; exit 1; }
        printf '%s %s ' "$mode" "$v"
        grep '^P10RUN_STOP_V1' "$w/$mode-$v/argv_v113.report.txt"
    done
done
