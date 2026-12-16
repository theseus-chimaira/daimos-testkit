#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}" "${V53_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
lib=$DAIMOS_REPO/userland/libc
incs="-I$DAIMOS_REPO/userland/toolchain -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
work=$(mktemp -d "$TMPDIR/active-meta-v53-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
for variant in reference packed; do
    case "$variant" in reference) size=4;; packed) size=3;; esac
    "$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs \
       -DV53_DEF_WORDS="$size" "-DV53_LINKER_SOURCE=\"$V53_WORK/active-dlink-$variant-v53.c\"" \
       -S "$self/daimos-p10super-active-meta-20261211-v53.c" -o "$work/$variant.s"
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
          --start 1000 --step-limit 12000000 --timeout 60 --workdir "$work/$variant-$cpu" \
          --name "active-meta-v53-$variant-$cpu" --expect __test_exit=0 \
          "$validation/daimos-test-crt0.s" "$work/$variant.s" "$V53_WORK/active-dobj-reuse-v53.s" \
          "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"
    done
done
