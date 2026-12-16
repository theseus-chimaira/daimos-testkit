#!/bin/sh
# Reuse V68 parser fixture with actual V88 shared-frame source/helper bodies.
set -eu
: "${PDP10_PREFIX:?}" "${V88_WORK:?}" "${DAIMOS_REPO:?}" "${V81_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/libc
w=$V88_WORK/parser-native
mkdir "$w"
incs="-I$DAIMOS_REPO/userland/toolchain -I$lib -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -fno-builtin -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-p10super-dobj-parse-20261211-v68.c" -o "$w/test.s"
for variant in reference shared; do
    case $variant in
    reference) set -- "$V81_WORK/alternatives/dobj-read-v81.s";;
    shared) d=$V88_WORK/variants/alternatives-dlink/both-small
            set -- "$d/06-dobj-read-v81-v88.s" "$d/frame-large-v88.s" "$d/frame-small-v88.s";;
    esac
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 12000000 --timeout 60 --workdir "$w/$variant-$cpu" --name "dobj-frame-v88-$variant-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$w/test.s" "$@" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcpy.s"
    done
done
