#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${TMPDIR:?}"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/minit-bindings-v20261210_4.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
python3 - "$k/modules/module_minit.c" "$work/minit-bindings-actual-v20261210_4.c" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
parts=[]
for signature in ('static void\nstorage_patch_jump(', 'static void\nminit_bind_v20261210_3(', 'void\nmfsdev_install_minit(', 'void\nmfsdev_minit('):
    start=s.index(signature)
    end=s.index('\n}',start)+2
    parts.append(s[start:end])
Path(sys.argv[2]).write_text('\n\n'.join(parts)+'\n')
PY
${HOST_CC:-cc} -std=c99 -O2 -Wall -Wextra -Werror \
    -I"$work" -I"$k/core" -I"$k/fs" -I"$k/storage" -idirafter "$PDP10_PREFIX/include" \
    "$here/daimos-minit-bindings-v20261210_4.c" -o "$work/test"
"$work/test"
