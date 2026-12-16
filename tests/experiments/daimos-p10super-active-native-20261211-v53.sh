#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}" "${V53_WORK:?}" "${DAIMOS_REPO:?}" 
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
lib=$DAIMOS_REPO/userland/libc
incs="-I$DAIMOS_REPO/userland/toolchain -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
work=$(mktemp -d "$TMPDIR/active-native-v53-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs -S "$self/daimos-p10super-active-native-20261211-v53.c" -o "$work/test.s"
for variant in reference reuse; do
    set --
    if [ "$variant" != reference ]; then set -- "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"; fi
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
          --start 1000 --step-limit 12000000 --timeout 60 --workdir "$work/$variant-$cpu" \
          --name "active-native-v53-$variant-$cpu" --expect __test_exit=0 \
          "$validation/daimos-test-crt0.s" "$work/test.s" "$V53_WORK/active-dobj-$variant-v53.s" "$@"
    done
done
