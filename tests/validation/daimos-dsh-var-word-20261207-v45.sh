#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${PDP10_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-var-word-v45.XXXXXX")
echo "Native descriptor evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for compiler in gcc kcc; do
    case $compiler in
        gcc) cc=$PDP10_GCC; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6' ;;
        kcc) cc=$PDP10_PREFIX/bin/kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas' ;;
    esac
    "$cc" $flags $incs -I"$PDP10_PREFIX/include" -S "$base/daimos-dsh-var-word-20261207-v45.c" -o "$w/$compiler.s"
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --emulator simh \
        --mode deposit --exec-mode go --start 1000 --timeout 60 \
        --workdir "$w/$compiler" --name "dsh-var-word-v45-$compiler" \
        --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" \
        "$w/$compiler.s" "$DAIMOS_REPO/userland/dsh/dsh_var_pdp6.s" \
        "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$compiler.log" 2>&1 || { tail -40 "$w/$compiler.log"; exit 1; }
    echo "PASS $compiler: 64 native slots, all lengths, export, refusal, reuse and ownership"
done
