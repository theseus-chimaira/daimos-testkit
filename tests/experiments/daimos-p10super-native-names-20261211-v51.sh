#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}" "${V51_WORK:?}" "${DAIMOS_REPO:?}" "${TOOLS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
lib=$DAIMOS_REPO/userland/libc
incs="-I$TOOLS_REPO/native -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
work=$(mktemp -d "$TMPDIR/native-names-v51-test.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs -S "$self/daimos-p10super-native-names-20261211-v51.c" -o "$work/test.s"
for variant in reference strings unpack; do
    set --
    if [ "$variant" != reference ]; then set -- "$lib/strlen-v1.s" "$lib/strcmp-v1.s" "$lib/strcpy-v2.s"; fi
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
          --start 1000 --step-limit 12000000 --timeout 60 --workdir "$work/$variant-$cpu" \
          --name "native-names-v51-$variant-$cpu" --expect __test_exit=0 \
          "$validation/daimos-test-crt0-v1.s" "$work/test.s" "$V51_WORK/dobj-$variant-v51.s" "$@"
    done
done
