#!/bin/sh
set -eu
: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
: "${TMPDIR:?TMPDIR must be set}"

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work="$TMPDIR/daimos-testkit-file-pdp6-v1-$$"
mkdir -p "$work"
trap 'rm -rf "$work"' EXIT HUP INT TERM

cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
p10run="$PDP10_PREFIX/bin/p10run"
kernel="$DAIMOS_REPO/system/kernel"
inc="$kernel/fs"
storage="$kernel/storage"

"$cc" -std=c99 -Os -I"$inc" -I"$storage" -I"$kernel/core" -S "$here/test.c" -o "$work/test.s"
# Link the actual mount-owner guard, not a bypass at FILE publication.
{ printf '.text\n.globl vfs_dtfs_owner_admit_v1562\n';
  sed -n '/^vfs_dtfs_owner_admit_v1562:$/,/^; v1562: acquire a temporary/p' "$inc/vfs.s" | sed '$d';
} > "$work/owner.s"
PDP10_PREFIX="$PDP10_PREFIX" "$p10run" \
    --machine pdp6 --mode deposit --exec-mode go --timeout 10 \
    --workdir "$work/run" --name daimos-file-pdp6-v1 \
    --expect daimos_file_pdp6_result=0 --report "$work/report.txt" \
    "$here/start.s" "$work/test.s" "$here/stubs.s" "$inc/file_runtime.s" \
    "$kernel/core/ret.s" "$work/owner.s"
