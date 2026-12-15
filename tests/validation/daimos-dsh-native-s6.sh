#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
DSH_GCC=${DSH_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-native-s6-test.XXXXXX")
echo "Packed native primitive evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
# The C copy oracle is deliberately outside the production source tree.
ref=$base/../fixtures/native-c-reference
src=$DAIMOS_REPO/userland/dsh
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for compiler in gcc kcc; do
    case "$compiler" in
        gcc) cc=$DSH_GCC; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6';;
        kcc) cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas';;
    esac
    "$cc" $flags $incs -S "$base/daimos-dsh-native-s6.c" -o "$w/probe-$compiler.s"
    "$cc" $flags $incs -S "$src/dsh_s6_text.c" -o "$w/text-$compiler.s"
    "$cc" $flags $incs -S "$ref/dsh_s6_copy.c" -o "$w/copy-$compiler.s"
    for variant in portable native; do
        define=
        source=$ref/dsh_s6_test.c
        set -- "$w/copy-$compiler.s"
        if [ "$variant" = native ]; then
            define=-DDSH_NATIVE_S6
            source=$src/dsh_s6.c
            set -- "$src/dsh_s6_pdp6.s" "$src/dsh_s6_copy.s"
        fi
        "$cc" $flags $define $incs -S "$source" -o "$w/s6-$compiler-$variant.s"
        for emu in simh aap; do
            name=$compiler-$variant-$emu
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 4000000 --timeout 90 --workdir "$w/$name" --name dsh_native_s6 --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/exit.s" "$w/probe-$compiler.s" "$w/s6-$compiler-$variant.s" "$w/text-$compiler.s" "$@" > "$w/$name.log" 2>&1 || { tail -45 "$w/$name.log"; exit 1; }
            echo "DSH $compiler $variant $emu: PASS"
        done
    done
done
