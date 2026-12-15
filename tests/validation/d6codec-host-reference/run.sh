#!/bin/sh
# Compile and compare the current DAIMOS host block codec, never a mock.
set -eu
: "${TMPDIR:=$HOME/tmp}"
: "${DAIMOS_REPO:?set DAIMOS_REPO}"
: "${DAIMOS_BUILD_DXR_DIR:=$DAIMOS_REPO/build/system/boot/pdp6}"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-d6block-host.XXXXXX")
if [ "${D6BLOCK_HOST_KEEP:-0}" != 1 ]; then
    trap 'rm -rf "$work"' EXIT HUP INT TERM
fi
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -fPIC -shared \
    -o "$work/host-block.so" \
    "${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}/d6block-codec.c"
python3 -B "$here/check-host.py" \
    --boot "$DAIMOS_BUILD_DXR_DIR" \
    --library "$work/host-block.so"
