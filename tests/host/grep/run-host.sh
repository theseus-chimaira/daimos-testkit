#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/grep-host.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
set --
for d in boot core drivers fs mm modules proc storage; do
    set -- "$@" "-I$DAIMOS_REPO/system/kernel/$d"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    -DUTIL_GROUP=2 -DDAIMOS_UTILITY_PROGRAM=UTILITY_PROGRAM_GREP \
    -DDAIMOS_UTILITY_TOKEN=GREP "$@" \
    -I"$DAIMOS_REPO/userland/libc" -I"$DAIMOS_REPO/userland/exec" \
    -I"$PDP10_PREFIX/include" -o "$work/grep-host" \
    "$here/test-grep.c" "$here/../../lib/host-s6.c" \
    "$DAIMOS_REPO/userland/exec/utility.c" \
    "$DAIMOS_REPO/userland/libc/text.c" \
    "$DAIMOS_REPO/userland/libregsix/regsix-comp.c" \
    "$DAIMOS_REPO/userland/libregsix/regsix-exec.c" \
    "$DAIMOS_REPO/userland/libc/u.c"
"$work/grep-host"
