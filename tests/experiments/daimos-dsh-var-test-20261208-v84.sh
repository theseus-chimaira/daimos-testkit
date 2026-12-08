#!/bin/sh
# Matched native variable descriptor regression and AAP instruction count.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-var-test-v84.XXXXXX")
echo "Variable evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/dsh
incs="-I$lib -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -S "$base/../validation/daimos-dsh-var-word-20261207-v45.c" -o "$w/$compiler.s"
    for variant in old new; do
        if [ "$variant" = old ]; then src="$base/dsh-v79-replay-20261207/asm/dsh/dsh_var_pdp6.s"; else src="$base/daimos-dsh-var-20261208-v84.s"; fi
        p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/$compiler-$variant-simh" --name var_v84 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler.s" "$src" "$lib/dsh_s6_pdp6_v20.s" > "$w/$compiler-$variant-simh.log" 2>&1 || { tail -30 "$w/$compiler-$variant-simh.log"; exit 1; }
        echo "$compiler $variant SIMH PASS"
        if [ "$compiler" = gcc ]; then
            p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --start 1000 --timeout 120 --workdir "$w/$compiler-$variant-aap" --name var_v84 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler.s" "$src" "$lib/dsh_s6_pdp6_v20.s" > "$w/$compiler-$variant-aap.log" 2>&1 || { tail -30 "$w/$compiler-$variant-aap.log"; exit 1; }
            printf '%s ' "$variant"; grep '^P10RUN_STOP_V1' "$w/$compiler-$variant-aap/var_v84.report.txt"
        fi
    done
done
