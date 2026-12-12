#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
work=$(mktemp -d "$TMPDIR/text-sink-lifetime-v369.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
set --
for dir in boot core drivers fs mm modules proc storage; do
    set -- "$@" "-I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    -DU_TEXT_SINK_ALLOC_V369=sink_alloc_v369 \
    -DU_TEXT_SINK_FREE_V369=sink_free_v369 \
    "$@" -I"$DAIMOS_REPO/userland/libc" -I"$PDP10_PREFIX/include" \
    -o "$work/test-v369" "$here/test-v369.c" \
    "$DAIMOS_REPO/userland/libc/cat_stream_v1814.c" \
    "$DAIMOS_REPO/userland/libc/cat-copy-line-v20261212-3.c" \
    "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/libc/u.c"
"$work/test-v369"
