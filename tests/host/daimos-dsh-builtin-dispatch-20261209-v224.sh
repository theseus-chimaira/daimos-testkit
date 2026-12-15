#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${DSH_META_BASE:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-builtin-host-v224.XXXXXX")
echo "V224 host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src=$DAIMOS_REPO/userland/dsh
python3 - "$src" "$DSH_META_BASE/userland/dsh" "$w" <<'PY'
from pathlib import Path
import sys
a,b,w=map(Path,sys.argv[1:])
s=(a/'dsh_exec.c').read_text()
r=(b/'dsh_exec.c').read_text()
t=(a/'dsh_pipe_worker.h').read_text()
out=s[s.index('enum dsh_builtin_id {'):s.index('/* READ consumes')]
out+=r[r.index('static int\ndsh_builtin_id('):r.index('/* READ consumes')].replace('dsh_builtin_id(', 'dsh_builtin_id_reference_v224(')
out+=t[t.index('#define DSH_SNAP_POS'):t.index('static int\ndsh_pipe_snapshot(')]
(w/'builtin-v224.h').write_text(out)
PY
incs="-I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include -I$w"
for dir in boot core drivers fs mm modules proc storage; do
 incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_MINIMAL_PROFILE=1 "$base/daimos-dsh-builtin-dispatch-20261209-v224.c" "$s6_test_source" -o "$w/test"
"$w/test"
