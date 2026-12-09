#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-history-vi-v170.XXXXXX")
echo "History cache evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    $incs -I"$PDP10_PREFIX/include" \
    "$base/daimos-dsh-history-vi-20261208-v170.c" \
    "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" \
    "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/dsh/dsh_env.c" \
    "$DAIMOS_REPO/userland/edcore/edcore_s6.c" \
    "$DAIMOS_REPO/userland/edcore/edcore_line_s6.c" -o "$work/test"
"$work/test"
