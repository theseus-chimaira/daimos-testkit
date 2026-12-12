#!/bin/sh
set -eu
: "${DAIMOS_REPO:?DAIMOS_REPO must name the source checkout}"
TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
export TMPDIR PDP10_PREFIX
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/cat-host-v20261212-1.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
set --
for dir in boot core drivers fs mm modules proc storage; do
    set -- "$@" "-I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    -DDAIMOS_CMD_PROGRAM=CMD_PROGRAM_CAT -DDAIMOS_CMD_TOKEN=CAT \
    "$@" -I"$DAIMOS_REPO/userland/libc" -I"$DAIMOS_REPO/userland/exec" \
    -I"$PDP10_PREFIX/include" -o "$work/cat-v1" \
    "$here/test-cat-v20261212-1.c" \
    "$DAIMOS_REPO/userland/exec/commands.c" \
    "$DAIMOS_REPO/userland/libc/cat_stream_v1814.c" \
    "$DAIMOS_REPO/userland/libc/cat_format-v20261212-1.c" \
    "$DAIMOS_REPO/userland/libc/s6-getflags-v20261212-3.c" \
    "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/libc/u.c"
"$work/cat-v1"
