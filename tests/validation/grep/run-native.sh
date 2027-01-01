#!/bin/sh
# Run the actual GREP binaries using the existing native DSH probe runner.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${GREP_GCC_DXR:?}" "${GREP_KCC_DXR:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/grep-native.XXXXXX")
echo "GREP native evidence: $work"
python3 - "$work" <<'PY'
import struct,sys
from pathlib import Path
words=[]
for line in ['ALPHA','BETA','A.*B']:
    words.append((1<<30)|len(line))
    for i in range(0,len(line),6):
        words.append(sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(line[i:i+6])))
(Path(sys.argv[1])/'input.words').write_bytes(b''.join(struct.pack('<Q',v) for v in words))
PY
for c in GREPGCC GREPKCC; do
    printf 'probe %s-basic\ncommand %s "^A" /CONFIG/GREPIN; ECHO GRC:$?\nline ^ALPHA$\nline ^A\\.\\*B$\nline ^GRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-count\ncommand %s -C "^A" /CONFIG/GREPIN; ECHO GRC:$?\nline ^2$\nline ^GRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-invert\ncommand %s -VN "^A" /CONFIG/GREPIN; ECHO GRC:$?\nline ^2:BETA$\nline ^GRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-miss\ncommand %s -X A /CONFIG/GREPIN; ECHO GRC:$?\nline ^GRC:1$\nend\n' "$c" "$c"
    printf 'probe %s-error\ncommand %s A /CONFIG/GREPMISSING; ECHO GRC:$?\nline ^GRC:2$\nend\n' "$c" "$c"
done > "$work/probes"
export D6FS_EXTRA_ARGS="-f /SYSTEM/EXEC/GREPGCC:$GREP_GCC_DXR:555:dxr -f /SYSTEM/EXEC/GREPKCC:$GREP_KCC_DXR:555:dxr -f /CONFIG/GREPIN:$work/input.words:444:binwords"
export EDCORE_EXTRA_PROBES="$work/probes" DSH_PROFILE=minimal
if [ "${DAIMOS_MACHINE:-pdp6}" = ka10 ]; then
    sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 64
else
    sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
fi
