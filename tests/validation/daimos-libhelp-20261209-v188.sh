#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/libhelp-tests-v188.XXXXXX")
echo "Libhelp native evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libc"
help="$DAIMOS_REPO/userland/libhelp"
incs="-I$lib -I$help -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags="-Pgnu99 -O -x=pdp6 -m=gas -I$PDP10_PREFIX/lib/kcc/include/"; fi
    for s in "$base/daimos-libhelp-20261209-v188.c" "$help/sixmd-topic.c" "$lib/u.c" "$lib/text.c"; do
        "$cc" $flags $incs -S "$s" -o "$w/$compiler-$(basename "$s" .c).s"
    done
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$compiler-$emu" --name libhelp_v188 --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$compiler-"*.s "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$help/sixmd-render.s" > "$w/$compiler-$emu.log" 2>&1 || { tail -30 "$w/$compiler-$emu.log"; exit 1; }
        echo "$compiler $emu PASS"
    done
done
