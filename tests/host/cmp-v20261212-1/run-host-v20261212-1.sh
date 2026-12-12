#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/cmp-host-v20261212-1.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
set --
for d in boot core drivers fs mm modules proc storage; do
    set -- "$@" "-I$DAIMOS_REPO/system/kernel/$d"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    -DUTIL_GROUP=2 -DDAIMOS_UTILITY_PROGRAM=UTILITY_PROGRAM_CMP \
    -DDAIMOS_UTILITY_TOKEN=CMP "$@" \
    -I"$DAIMOS_REPO/userland/libc" -I"$DAIMOS_REPO/userland/exec" \
    -I"$PDP10_PREFIX/include" -o "$work/cmp-v1" \
    "$here/test-cmp-v20261212-1.c" \
    "$DAIMOS_REPO/userland/exec/utility.c" \
    "$DAIMOS_REPO/userland/libc/cmp-v20261212-1.c" \
    "$DAIMOS_REPO/userland/libc/s6-getflags-v20261212-3.c" \
    "$DAIMOS_REPO/userland/libc/stream-words-v20261212-3.c" \
    "$DAIMOS_REPO/userland/libc/u.c"
"$work/cmp-v1"
