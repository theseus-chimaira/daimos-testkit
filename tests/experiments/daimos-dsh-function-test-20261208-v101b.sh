#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-function-test-v101b.XXXXXX")
echo "Function descriptor evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$base -I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for v in old new; do
    if [ "$v" = old ]; then src="$base/daimos-dsh-executor-20261208-v100.c"; else src="$base/daimos-dsh-executor-20261208-v101b.c"; fi
    python3 - "$src" "$w/function-body-v101.h" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text();a=s.index('static const kword_t *\nir58_arg(');b=s.index('static int dsh_wild_match(',a);c=s.index('static ',s.rfind('\nstatic ',0,s.index('\ndsh_find_function(')));d=s.index('static int\ndsh_exec_function(',c);e=s.index('static const unsigned int shape[]');f=s.index('/* Return zero only after verifying',e)
Path(sys.argv[2]).write_text(s[a:b]+s[c:d]+s[e:f]+'''\nstatic const struct dsh_function_store *test_find(const struct dsh_s6 *name) { const struct dsh_function_store *fn=dsh_find_function(name); return fn && fn->name ? fn : 0; }\n''')
PY
    for compiler in gcc kcc; do
        if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
        "$cc" $flags $incs -S "$base/daimos-dsh-function-test-20261208-v101.c" -o "$w/$compiler-$v.s"
        p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/$compiler-$v-simh" --name fn_v101b --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler-$v.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler-$v-simh.log" 2>&1 || { tail -30 "$w/$compiler-$v-simh.log"; exit 1; }
        echo "$compiler $v SIMH PASS"
        if :; then
            p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --start 1000 --timeout 120 --workdir "$w/$compiler-$v-aap" --name fn_v101b --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler-$v.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler-$v-aap.log" 2>&1 || { tail -30 "$w/$compiler-$v-aap.log"; exit 1; }
            printf '%s ' "$v"; grep '^P10RUN_STOP_V1' "$w/$compiler-$v-aap/fn_v101b.report.txt"
        fi
    done
done
