#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
src=$1
w=$(mktemp -d "$TMPDIR/dsh-flat-arena-owner-v63.XXXXXX")
echo "Flat arena ownership evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$src" "$w" <<'PY'
from pathlib import Path
import sys
src,w=map(Path,sys.argv[1:])
s=(src/'executor-v63.c').read_text()
a=s.index('static int\ndsh_script_depth(')
b=s.index('int\ndsh_script_finish(',a)
(w/'owner-functions-v63.inc').write_text(s[a:b])
PY
incs="-I$base -I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-flat-arena-owner-20261207-v63.c" "$src/parser-v63.c" "$src/lexer-v63.c" "$src/parser-v62.c" "$base/daimos-dsh-postfix-20261207-v62.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$DAIMOS_REPO/userland/dsh/dsh_parse.c" -o "$w/host"
"$w/host"
