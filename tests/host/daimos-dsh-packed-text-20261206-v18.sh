#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-packed-text-v18.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for profile in full packed; do
    flags=
    if [ "$profile" = packed ]; then flags=-DU_LIBC_PACKED_ONLY; fi
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror $flags $incs -I"$PDP10_PREFIX/include" "$base/daimos-dsh-packed-text-20261206-v18.c" "$DAIMOS_REPO/userland/libc/text.c" -o "$w/$profile"
    "$w/$profile"
done
