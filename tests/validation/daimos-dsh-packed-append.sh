#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
PDP10_GCC=${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-packed-append.XXXXXX")
echo "SIXBIT append evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
src="$base/daimos-dsh-packed-append.c"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" "$src" "$s6_test_source" -o "$w/host"
"$w/host"
echo 'PASS host: packed append, all 4355 length pairs per entry (three append entries)'
for compiler in gcc kcc; do
    case $compiler in
        gcc) cc=$PDP10_GCC; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6' ;;
        kcc) cc=$PDP10_PREFIX/bin/kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas' ;;
    esac
    "$cc" $flags $incs -I"$PDP10_PREFIX/include" -S "$src" -o "$w/$compiler.s"
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --emulator simh \
        --mode deposit --exec-mode go --start 1000 --timeout 60 \
        --workdir "$w/$compiler" --name "dsh-packed-append-$compiler" \
        --expect __test_exit=0 "$base/daimos-test-crt0.s" \
        "$w/$compiler.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" > "$w/$compiler.log" 2>&1 || { tail -40 "$w/$compiler.log"; exit 1; }
    echo "PASS $compiler: native packed append, all 4355 length pairs per entry (three append entries)"
done
