#!/bin/sh
set -eu
: "${DAIMOS_REPO:?DAIMOS_REPO must name the source checkout}"
TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
export TMPDIR PDP10_PREFIX
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/cat-host.XXXXXX")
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
    -I"$PDP10_PREFIX/include" -o "$work/cat-host" \
    "$here/test-cat.c" \
    "$DAIMOS_REPO/userland/exec/commands.c" \
    "$DAIMOS_REPO/userland/libc/cat_stream.c" \
    "$DAIMOS_REPO/userland/libc/cat_format.c" \
    "$DAIMOS_REPO/userland/libc/word-copy.c" \
    "$DAIMOS_REPO/userland/libc/s6-getflags.c" \
    "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/libc/u.c"
"$work/cat-host"
