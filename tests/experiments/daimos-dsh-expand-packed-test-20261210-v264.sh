#!/bin/sh
# Reuse V209 parameter and positional fixtures; current range API uses
# the existing hosted slice reference from the V202 packet fixture.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_LEX_ORACLE:?V214 lexer source}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")/../host" && pwd)}
w=$(mktemp -d "$TMPDIR/dsh-expand-host-v264.XXXXXX")
echo "V264 host evidence: $w"
src=$DAIMOS_REPO/userland/dsh
incs="-I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
python3 - "$base/daimos-dsh-run-packed-20261209-v202.c" "$w/slice.c" <<'PY'
import sys
from pathlib import Path
p,q=map(Path,sys.argv[1:]);s=p.read_text();a=s.index('void u_s6_slice(');b=s.index('\n}',a)+2;q.write_text('#include "dsh.h"\n'+s[a:b]+'\n')
PY
# V253 removed the redundant arg0 pointer; identity remains unchanged.
sed '/state.arg0 = &state.identity;/d' "$base/daimos-dsh-positional-expansion-20261209-v209.c" > "$w/daimos-dsh-positional-expansion-20261209-v209.c"
cp "$base/daimos-dsh-parameter-20261209-v209.c" "$w/daimos-dsh-parameter-20261209-v209.c"
for minimal in 0 1; do
 for f in daimos-dsh-parameter-20261209-v209 daimos-dsh-positional-expansion-20261209-v209; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_MINIMAL_PROFILE=$minimal "$w/$f.c" "$src/dsh_env.c" "$src/dsh_s6.c" "$src/dsh_s6_text_v257.c" "$src/dsh_s6_copy_v257.c" "$DSH_LEX_ORACLE/userland/dsh/dsh_lex.c" "$w/slice.c" -o "$w/$f-$minimal"
    "$w/$f-$minimal"
 done
done
