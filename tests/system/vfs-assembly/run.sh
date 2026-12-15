#!/bin/sh
set -eu
ROOT=${DAIMOS_ROOT:-$HOME/git/DAIMOS}
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
OUT=$(mktemp "$TMPDIR/vfs-assembly.XXXXXX")
trap 'rm -f "$OUT"' EXIT HUP INT TERM
das -C -O "$OUT" "$ROOT/system/kernel/fs/vfs.s"
test -s "$OUT"
echo 'vfs-assembly: relocatable DAS PASS (assembly only)'
