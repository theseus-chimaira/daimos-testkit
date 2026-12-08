#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-var-range-test-v85.XXXXXX")
echo "Range lookup evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
# Exact original private range helper, with only external visibility.
python3 - "$1" "$w/old.c" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text();a=s.index('static const struct dsh_s6 *\ndsh_var_get_range(');b=s.index('\nint\ndsh_expand_record(',a);Path(sys.argv[2]).write_text('#include "dsh.h"\n'+s[a:b].replace('static const','const',1))
PY
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -S "$base/daimos-dsh-var-range-test-20261208-v85.c" -o "$w/$compiler.s"
    "$cc" $flags $incs -S "$w/old.c" -o "$w/$compiler-old.s"
    for variant in old new; do
        if [ "$variant" = old ]; then src="$w/$compiler-old.s"; else src="$base/daimos-dsh-var-range-20261208-v85.s"; fi
        p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/$compiler-$variant-simh" --name var_range_v85 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler.s" "$src" "$base/daimos-dsh-var-20261208-v84.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler-$variant-simh.log" 2>&1 || { tail -30 "$w/$compiler-$variant-simh.log"; exit 1; }
        echo "$compiler $variant SIMH PASS"
        if [ "$compiler" = gcc ]; then
            p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --start 1000 --timeout 120 --workdir "$w/$compiler-$variant-aap" --name var_range_v85 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler.s" "$src" "$base/daimos-dsh-var-20261208-v84.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler-$variant-aap.log" 2>&1 || { tail -30 "$w/$compiler-$variant-aap.log"; exit 1; }
            printf '%s ' "$variant"; grep '^P10RUN_STOP_V1' "$w/$compiler-$variant-aap/var_range_v85.report.txt"
        fi
    done
done
