#!/bin/sh
# Native multiline reader differential using the existing DCS fixture.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-reader-lines-v217.XXXXXX")
echo "V217 multiline evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" <<'PY'
from pathlib import Path
import sys
w=Path(sys.argv[1])
(w/'long.txt').write_text('BEGIN\n'+('ECHO '+'A'*64+' '+'B'*64+'\n')*7+'END\n',encoding='ascii')
(w/'valid.txt').write_text('BEGIN\nECHO BEFORE\n# COMMENT\n\nIF TRUE THEN\nECHO INSIDE\nFI\nEND\nECHO AFTER\n',encoding='ascii')
(w/'bad.txt').write_text('BEGIN\nECHO MUSTNOTRUN\nECHO >\nECHO MUSTNOTRUN\nEND\nECHO MUSTNOTRUN\n',encoding='ascii')
(w/'lexbad.txt').write_text("BEGIN\nECHO MUSTNOTRUN\nECHO 'UNCLOSED\nEND\nECHO MUSTNOTRUN\n",encoding='ascii')
(w/'eof.txt').write_text('BEGIN\nECHO MUSTNOTRUN\n',encoding='ascii')
(w/'empty.txt').write_text('',encoding='ascii')
(w/'limit.txt').write_text('BEGIN\n'+('ECHO MUSTNOTRUN\n')*12+'END\n',encoding='ascii')
(w/'after.txt').write_text('ECHO OK\n',encoding='ascii')
PY
export DSH_PROFILE=minimal
export EDCORE_EXTRA_PROBES="$base/../../probes/daimos-dsh-reader-lines-20261209-v217.txt"
export D6FS_EXTRA_ARGS=""
for n in long valid bad lexbad eof empty limit after; do
 "$PDP10_PREFIX/bin/s6text" --encode "$w/$n.txt" "$w/$n.s6rec"
 N=$(printf '%s' "$n" | tr 'a-z' 'A-Z')
 D6FS_EXTRA_ARGS="$D6FS_EXTRA_ARGS -f /CONFIG/V217$N:$w/$n.s6rec:644:binwords"
done
sh "$base/daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
