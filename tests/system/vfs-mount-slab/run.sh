#!/bin/sh
set -eu
ROOT=${DAIMOS_ROOT:-$HOME/git/DAIMOS}
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
OUT=$(mktemp "$TMPDIR/vfs-mount-slab.XXXXXX")
trap 'rm -f "$OUT"' EXIT HUP INT TERM
${CC:-cc} -std=c99 -Wall -Wextra -Werror \
    -I"$ROOT/system/kernel/boot" -I"$ROOT/system/kernel/fs" \
    -I"$ROOT/system/kernel/core" -I"$ROOT/system/kernel/mm" \
    "$ROOT/system/kernel/boot/vfs_mount_slab.c" \
    "$ROOT/system/kernel/fs/vfs_mount_layout.c" \
    "$(dirname "$0")/test.c" -o "$OUT"
"$OUT"
echo 'vfs-mount-slab: PASS'
