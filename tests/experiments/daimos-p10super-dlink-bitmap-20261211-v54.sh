#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}" "${V54_WORK:?}" "${V53_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
lib=$DAIMOS_REPO/userland/libc
incs="-I$DAIMOS_REPO/userland/toolchain -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
work=$(mktemp -d "$TMPDIR/dlink-bitmap-v54-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
for variant in reference combined; do
    case "$variant" in reference) dynamic=0;; combined) dynamic=1;; esac
    "$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs \
       -DV54_DYNAMIC="$dynamic" "-DV54_LINKER_SOURCE=\"$V54_WORK/dlink-$variant-v54.c\"" \
       -S "$self/daimos-p10super-dlink-bitmap-20261211-v54.c" -o "$work/$variant.s"
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
          --start 1000 --step-limit 12000000 --timeout 60 --workdir "$work/$variant-$cpu" \
          --name "dlink-bitmap-v54-$variant-$cpu" --expect __test_exit=0 \
          "$validation/daimos-test-crt0.s" "$work/$variant.s" "$V53_WORK/active-dobj-reuse-v53.s" \
          "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"
    done
done
