#!/bin/sh
# V218 differential fixture with the original V214 oracle and current lexer.
set -eu
: "${DAIMOS_REPO:?V214 oracle source}" "${DSH_PULL_TREE:?candidate}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")/../host" && pwd)}
w=$(mktemp -d "$TMPDIR/dsh-parser-state-test-v242.XXXXXX")
echo "V242 parser oracle evidence: $w"
src=$DAIMOS_REPO/userland/dsh
pull=$DSH_PULL_TREE/userland/dsh
# Preserve the old keyword oracle and link the actual candidate class table.
python3 - "$pull/dsh_s6.c" "$w/class.c" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
a=s.index('/* One counted SIXBIT record of six-bit class values.')
b=s.index('/* Best-effort terminal diagnostics:',a)
Path(sys.argv[2]).write_text('#include "dsh.h"\n'+s[a:b])
PY
incs="-I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_MINIMAL_PROFILE=1 -DDSH_FLAT_LEX_ONLY_V198 "$base/daimos-dsh-single-pass-20261209-v218.c" "$base/daimos-dsh-postfix-oracle-20261209-v197.c" "$src/dsh_postfix_parse_v197.c" "$src/dsh_s6.c" "$src/dsh_lex.c" "$base/daimos-dsh-lexer-oracle-20261209-v198.c" "$src/dsh_parse.c" "$pull/dsh_postfix_parse_v197.c" "$pull/dsh_lex.c" "$w/class.c" -o "$w/test"
"$w/test"
