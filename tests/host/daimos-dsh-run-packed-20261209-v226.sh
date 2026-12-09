#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-run-host-v226.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
EXTRA_FLAGS="-DDSH_MINIMAL_PROFILE=1 -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_HISTORY=0"
for completion in 0; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" $EXTRA_FLAGS -DDSH_ENABLE_COMPLETION="$completion" "$base/daimos-dsh-run-packed-20261209-v226.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$w/test-$completion"
    "$w/test-$completion"
done
