#!/bin/sh
# Native logical-vector oracle for original and shared immutable argv.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-shared-argv-test-v112.XXXXXX")
echo "Argument arena evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
python3 - "$base/daimos-dsh-executor-shared-argv-20261208-v112.c" "$w" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text();w=Path(sys.argv[2])
a=s.index('#define DSH_ARGV_LOCAL_WORDS')
b=s.index('/* Native arena helpers',a)
c=s.index('extern int dsh_argv_insert(',b)
d=s.index('/* Return the count of inserted unquoted alias words',c)
h='#include "dsh.h"\n#include "dsh_heap.h"\n'
(w/'init.c').write_text(h+s[a:b].replace('static void\n','void\n'))
(w/'shared.c').write_text(h+s[a:s.index('static void\ndsh_argv_init',a)]+s[c:d].replace('static int\n','int\n').replace('static void\n','void\n'))
PY
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -S "$w/init.c" -o "$w/$compiler-init.s"
    "$cc" $flags $incs -S "$w/shared.c" -o "$w/$compiler-shared.s"
    for variant in old new; do
        if [ "$variant" = old ]; then extra=; set --; else extra=-DDSH_SHARED_V112; set -- "$w/$compiler-shared.s"; fi
        "$cc" $flags $incs $extra -S "$base/daimos-dsh-shared-argv-test-20261208-v112.c" -o "$w/$compiler-$variant.s"
        for emu in simh aap; do
            if [ "$emu" = simh ]; then mode=go; limit=; else mode=step; limit='--step-limit 20000000'; fi
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" $limit --start 1000 --timeout 120 --workdir "$w/$compiler-$variant-$emu" --name argv_v112 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler-$variant.s" "$w/$compiler-init.s" "$@" "$base/daimos-dsh-argv-native-20261208-v87.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler-$variant-$emu.log" 2>&1 || { tail -30 "$w/$compiler-$variant-$emu.log"; exit 1; }
            echo "$compiler $variant $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$w/$compiler-$variant-$emu/argv_v112.report.txt"; fi
        done
    done
done
