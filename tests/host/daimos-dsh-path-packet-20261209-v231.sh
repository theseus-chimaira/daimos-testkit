#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-worker-host-v231.XXXXXX")
echo "V231 host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src=$DAIMOS_REPO/userland/dsh
incs="-I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for fixture in daimos-dsh-profile-20261209-v228 daimos-dsh-run-packed-20261209-v231; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_MINIMAL_PROFILE=1 -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_COMPLETION=0 "$base/$fixture.c" "$src/dsh_s6.c" "$src/dsh_interactive.c" -o "$w/$fixture"
    "$w/$fixture"
done
