#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-argv-native-v204.XXXXXX")
echo "Argument arena evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
python3 - "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$w" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text();w=Path(sys.argv[2]);a=s.index('#define DSH_ARGV_LOCAL_WORDS');b=s.index('#endif',s.index('#ifdef DSH_NATIVE_ARGV_V204',a)); s=s[:s.index('#ifdef DSH_NATIVE_ARGV_V204',a)]+s[s.index('#else',a)+len('#else\n'):b]+s[b+len('#endif'):]; b=s.index('static int\ndsh_alias_expand(',a);c=s.index('static int\ndsh_argv_store(',a);h='#include "dsh.h"\n#include "dsh_heap.h"\n'
(w/'old.c').write_text(h+s[a:b].replace('static void\n','void\n').replace('static int\n','int\n'))
(w/'init.c').write_text(h+s[a:c].replace('static void\n','void\n'))
PY
for compiler in gcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -S "$base/../experiments/daimos-dsh-argv-test-20261208-v87.c" -o "$w/$compiler.s"
    "$cc" $flags $incs -S "$w/old.c" -o "$w/$compiler-old.s"
    "$cc" $flags $incs -S "$w/init.c" -o "$w/$compiler-init.s"
    for variant in old new; do
        if [ "$variant" = old ]; then set -- "$w/$compiler-old.s"; else set -- "$w/$compiler-init.s" "$DAIMOS_REPO/userland/dsh/dsh_argv_pdp6_v87.s"; fi
        p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/$compiler-$variant-simh" --name argv_v87 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler.s" "$@" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler-$variant-simh.log" 2>&1 || { tail -30 "$w/$compiler-$variant-simh.log"; exit 1; }
        echo "$compiler $variant SIMH PASS"
        if [ "$compiler" = gcc ]; then
            p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --start 1000 --timeout 120 --workdir "$w/$compiler-$variant-aap" --name argv_v87 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler.s" "$@" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler-$variant-aap.log" 2>&1 || { tail -30 "$w/$compiler-$variant-aap.log"; exit 1; }
            printf '%s ' "$variant"; grep '^P10RUN_STOP_V1' "$w/$compiler-$variant-aap/argv_v87.report.txt"
        fi
    done
done
