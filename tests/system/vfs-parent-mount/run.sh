#!/bin/sh
set -eu
ROOT=${DAIMOS_ROOT:-$HOME/git/DAIMOS}
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
OUT=$(mktemp "$TMPDIR/vfs-parent-mount.XXXXXX")
trap 'rm -f "$OUT"' EXIT HUP INT TERM
das -O "$OUT" "$ROOT/system/kernel/fs/vfs_parent_mount.s"
test -s "$OUT"
echo 'vfs-parent-mount: DAS PASS (native execution pending)'
