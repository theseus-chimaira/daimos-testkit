#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}" "${V56_WORK:?}" "${V53_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
lib=$DAIMOS_REPO/userland/libc
incs="-I$DAIMOS_REPO/userland/toolchain -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
work=$(mktemp -d "$TMPDIR/dlink-reloc-v56-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
sed -n '/^static int$/ { N; /opcode_writes_ea(/ { :a; p; n; /^}/ { p; b; }; b a; }; }' "$V56_WORK/dlink-reference-v56.c" | sed 's/opcode_writes_ea/reference_opcode_v55/g' > "$work/opcode-reference.h"
for variant in reference selected; do
    fixed=0
    dynamic=1
    "$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs \
       -DV54_DYNAMIC="$dynamic" -DV55_FIXED="$fixed" "-DV56_LINKER_SOURCE=\"$V56_WORK/dlink-$variant-v56.c\"" "-DV56_REFERENCE_PREDICATE=\"$work/opcode-reference.h\"" \
       -S "$self/daimos-p10super-dlink-reloc-20261211-v56.c" -o "$work/$variant.s"
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
          --start 1000 --step-limit 12000000 --timeout 60 --workdir "$work/$variant-$cpu" \
          --name "dlink-reloc-v56-$variant-$cpu" --expect __test_exit=0 \
          "$validation/daimos-test-crt0.s" "$work/$variant.s" "$V53_WORK/active-dobj-reuse-v53.s" \
          "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"
    done
done
