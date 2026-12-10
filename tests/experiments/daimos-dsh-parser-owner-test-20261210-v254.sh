#!/bin/sh
# Keep the independent V214 oracle's original types. The pull-parser
# fixture alone uses the candidate's actual, smaller owner declaration.
set -eu
: "${DAIMOS_REPO:?V214 oracle source}" "${DSH_PULL_TREE:?candidate}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
base=${DSH_TEST_BASE:-$base}
w=$(mktemp -d "$TMPDIR/dsh-parser-owner-test-v254.XXXXXX")
echo "V254 oracle ABI evidence: $w"
for f in daimos-dsh-postfix-oracle-20261209-v197.c daimos-dsh-lexer-oracle-20261209-v198.c; do
        ln -s "$base/../host/$f" "$w/$f"
done
python3 - "$base/../host/daimos-dsh-single-pass-20261209-v218.c" "$DSH_PULL_TREE/userland/dsh/dsh.h" "$w/daimos-dsh-single-pass-20261209-v218.c" <<'PY'
import sys
from pathlib import Path
p,q,r=map(Path,sys.argv[1:]);s=p.read_text();t=q.read_text()
a=t.index('struct dsh_script {');b=t.index('\nvoid dsh_s6_clear',a)
old='#include "dsh_exec.c"';assert s.count(old)==1
s=s.replace(old,'#define dsh_script dsh_script_oracle_v254\n#define dsh_state dsh_state_oracle_v254\n'+old+'\n#undef dsh_script\n#undef dsh_state\n#undef DSH_SCRIPT_INIT\nstruct dsh_state;\n'+t[a:b],1)
r.write_text(s)
PY
DSH_TEST_BASE="$w" sh "$base/daimos-dsh-parser-state-test-20261210-v242.sh"
