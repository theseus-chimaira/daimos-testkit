#!/bin/sh
set -eu
: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
: "${TMPDIR:?TMPDIR must be set}"

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work="$TMPDIR/daimos-testkit-file-walk-pdp6-v1-$$"
mkdir -p "$work"
trap 'rm -rf "$work"' EXIT HUP INT TERM

machine=${DAIMOS_MACHINE:-pdp6}
cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
p10run="$PDP10_PREFIX/bin/p10run"
kernel="$DAIMOS_REPO/system/kernel"
inc="$kernel/fs"
storage="$kernel/storage"

"$cc" -std=c99 -Os -I"$PDP10_PREFIX/include" -I"$inc" -I"$storage" -I"$kernel/core" -S \
    "$here/test.c" -o "$work/test.s"
# Exercise the assembly actually selected by the KCORE build, retaining
# the original C source as the reference for older checkouts.
if test -f "$inc/file_walk.s"; then
    cp "$inc/file_walk.s" "$work/file.s"
else
    "$cc" -std=c99 -Os -DFILE_OPEN_PDP6_ASM=1 -I"$PDP10_PREFIX/include" -I"$inc" -I"$storage" -I"$kernel/core" -S \
        "$inc/file.c" -o "$work/file.s"
fi
# Link the production leaves needed by this fixture, not the unrelated
# FILE descriptor/PIPE/MM operations that have their own regression tests.
python3 - "$kernel" "$work/file-runtime.s" <<'PYLEAVES'
from pathlib import Path
import sys
k=Path(sys.argv[1])
s=(k/'fs/file_runtime.s').read_text()
v=(k/'fs/vfs.s').read_text()
fragments=[
    s[s.index('file_check_access:\n'):s.index('; int file_open(')],
    s[s.index('file_path_char:\n'):s.index('        .globl  kret_zero',s.index('file_path_char:\n'))],
    s[s.index('file_component:\n'):s.index('; int file_getcwd(')],
    s[s.index('file_chdir:\n'):s.index('; int file_mkdir(')],
    s[s.index('; int file_getcwd('):s.index('; Resolve a parent and enforce')],
    s[s.index('; Resolve an existing object, then format'):s.index('; int file_rename(')],
    v[v.index('vfs_dtfs_owner_admit:\n'):v.index('; v1562: acquire a temporary')],
]
exports=['file_check_access','file_access_stat','file_path_char',
         'file_component','file_chdir','vfs_dtfs_owner_admit']
Path(sys.argv[2]).write_text('.text\n'+''.join('.globl '+x+'\n' for x in exports)+''.join(fragments))
PYLEAVES
PDP10_PREFIX="$PDP10_PREFIX" "$p10run" \
    --machine "$machine" --mode deposit --exec-mode go --timeout 10 \
    --workdir "$work/run" --name daimos-file-walk-pdp6-v1 \
    --expect daimos_file_walk_pdp6_result=0 --report "$work/report.txt" \
    "$here/start.s" "$work/test.s" "$work/file.s" "$here/stubs.s" \
    "$work/file-runtime.s" "$kernel/core/ret.s"
