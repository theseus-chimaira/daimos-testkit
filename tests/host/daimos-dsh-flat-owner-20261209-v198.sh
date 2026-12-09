#!/bin/sh
# Reuse the V102 differential/relocation/guard matrix with current sources.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-flat-owner-v198.XXXXXX")
echo "V198 owner evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src=$DAIMOS_REPO/userland/dsh
incs="-I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for minimal in 0 1; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_MINIMAL_PROFILE=$minimal -DDSH_FLAT_LEX_ONLY_V198 "$base/daimos-dsh-flat-owner-20261209-v198.c" "$src/dsh_s6.c" "$src/dsh_lex.c" -o "$w/test-$minimal"
    "$w/test-$minimal"
done
