#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-minimal-start-v7.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    $incs -I"$PDP10_PREFIX/include" \
    -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_COMPLETION=0 \
    "$base/daimos-dsh-minimal-start-20261206-v7.c" \
    "$DAIMOS_REPO/userland/dsh/dsh_init.c" \
    "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$work/test"
"$work/test"
