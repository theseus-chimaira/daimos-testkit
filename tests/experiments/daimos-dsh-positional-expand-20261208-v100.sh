#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-positional-expand-v100.XXXXXX")
echo "Positional expansion evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
mkdir "$w/old" "$w/new"
cp "$DAIMOS_REPO/userland/dsh/dsh.h" "$w/old/dsh.h"
sed '/        const struct dsh_s6 \*arg0;/d; /        const struct dsh_s6 \*args;/d' "$w/old/dsh.h" > "$w/new/dsh.h"
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for v in old new; do
        extra=; src="$base/daimos-dsh-expansion-20261208-v100.c"
        if [ "$v" = old ]; then extra=-DOLD_STATE; src="$base/daimos-dsh-expansion-20261208-v85.c"; fi
        "$c" $flags -I"$w/$v" $incs $extra -S "$base/daimos-dsh-positional-expand-20261208-v100.c" -o "$w/$cc-$v-test.s"
        "$c" $flags -I"$w/$v" $incs -S "$src" -o "$w/$cc-$v-env.s"
        for emu in simh aap; do
            mode=go; [ "$emu" != aap ] || mode=step
            dir="$w/$cc-$v-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --start 1000 --timeout 120 --workdir "$dir" --name positional_v100 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$cc-$v-test.s" "$w/$cc-$v-env.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" "$DAIMOS_REPO/userland/libc/uint-s6-v1.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$cc $v $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/positional_v100.report.txt"; fi
        done
    done
done
