#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}" "${V51_WORK:?}" "${DAIMOS_REPO:?}" "${TOOLS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
lib=$DAIMOS_REPO/userland/libc
work=$(mktemp -d "$TMPDIR/native-names-v51-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
# This experiment compares historical objects, not the current native ABI.
# Recover the original interface from Git instead of keeping a second
# native implementation in the production source tree.
git -C "$TOOLS_REPO" show dde0fb9a765670096919aafd710f6dd079a4e608:native/dobj_native.h > "$work/dobj_native.h"
incs="-I$work -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs -S "$self/daimos-p10super-native-names-20261211-v51.c" -o "$work/test.s"
for variant in reference strings unpack; do
    set --
    if [ "$variant" != reference ]; then set -- "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"; fi
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
          --start 1000 --step-limit 12000000 --timeout 60 --workdir "$work/$variant-$cpu" \
          --name "native-names-v51-$variant-$cpu" --expect __test_exit=0 \
          "$validation/daimos-test-crt0.s" "$work/test.s" "$V51_WORK/dobj-$variant-v51.s" "$@"
    done
done
