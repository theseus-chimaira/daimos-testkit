#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
DSH_GCC=${DSH_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-packed-records.XXXXXX")
echo "Packed records evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
# Record primitives and keyword recognition are independent of the
# removed AST parser. Link the same portable reference as other tests.
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-records.c" "$s6_test_source" -o "$w/host"
"$w/host"
echo 'Packed records host: PASS'
for compiler in gcc kcc; do
    case "$compiler" in
        gcc) cc=$DSH_GCC; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6';;
        kcc) cc=$PDP10_PREFIX/bin/kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas';;
    esac
    "$cc" $flags $incs -S "$base/daimos-dsh-records.c" -o "$w/$compiler-probe.s"
    "$cc" $flags $incs -DDSH_NATIVE_S6 -S "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$w/$compiler-s6.s"
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        name=$compiler-$emu
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 12000000 --timeout 120 --workdir "$w/$name" --name dsh_records --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$compiler-probe.s" "$w/$compiler-s6.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" > "$w/$name.log" 2>&1 || { tail -45 "$w/$name.log"; exit 1; }
        echo "Packed records $name: PASS"
    done
done
