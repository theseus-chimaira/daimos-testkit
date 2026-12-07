#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
: "${DAS_ROOT:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/das-chain-host-20261207-v32.XXXXXX")
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
"${CC:-cc}" -std=c99 -O2 -Wall -Wextra -I"$DAS_ROOT" \
    -I"$DAIMOS_REPO/system/kernel/boot" -I"$DAIMOS_REPO/system/kernel/core" \
    -I"$DAIMOS_REPO/system/kernel/drivers" -I"$DAIMOS_REPO/system/kernel/fs" \
    -I"$DAIMOS_REPO/system/kernel/mm" -I"$DAIMOS_REPO/system/kernel/modules" \
    -I"$DAIMOS_REPO/system/kernel/proc" -I"$DAIMOS_REPO/system/kernel/storage" \
    -I"$DAIMOS_REPO/userland/libc" -I"$PDP10_PREFIX/include" \
    "$here/das-chain-20261207-v32.c" -o "$work/host-v1"
"$work/host-v1"
echo "Evidence: $work"
