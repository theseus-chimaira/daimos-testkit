#!/bin/sh
# Exercise DD on a real PDP-6 kernel using the existing DSH probe runner.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DD_GCC_DXR:?}" "${DD_KCC_DXR:?}" "${SIMH_PDP6:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/dd-native.XXXXXX")
echo "DD native evidence: $work"
python3 - "$work" <<'PY'
from pathlib import Path
import struct,sys
p=Path(sys.argv[1])
a=[(1<<36)-1]+list(range(1,67))
for name,words in [('input',a),('slice',a[10:25]),('patched',a[:7]+a[10:25]+a[22:])]:
    (p/(name+'.words')).write_bytes(b''.join(struct.pack('<Q',v) for v in words))
PY
for c in DDGCC DDKCC; do
    printf 'probe %s-copy\ncommand %s IF=/CONFIG/DDIN OF=/TEMP/DDOUT BS=9; ECHO DDRC:$?\nline ^67 WORDS COPIED$\nline ^DDRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-copy-exact\ncommand CMP /TEMP/DDOUT /CONFIG/DDIN; ECHO DDRC:$?\nline ^DDRC:0$\nend\n' "$c"
    printf 'probe %s-blocks\ncommand %s IF=/CONFIG/DDIN OF=/TEMP/DDSLICE IBS=5 OBS=7 SKIP=2 COUNT=3; ECHO DDRC:$?\nline ^15 WORDS COPIED$\nline ^DDRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-blocks-exact\ncommand CMP /TEMP/DDSLICE /CONFIG/DDEXPECT; ECHO DDRC:$?\nline ^DDRC:0$\nend\n' "$c"
    printf 'probe %s-notrunc\ncommand %s IF=/CONFIG/DDIN OF=/TEMP/DDOUT IBS=5 OBS=7 SKIP=2 SEEK=1 COUNT=3 CONV=NOTRUNC; ECHO DDRC:$?\nline ^15 WORDS COPIED$\nline ^DDRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-notrunc-exact\ncommand CMP /TEMP/DDOUT /CONFIG/DDPATCH; ECHO DDRC:$?\nline ^DDRC:0$\nend\n' "$c"
    printf 'probe %s-overflow\ncommand %s BS=68719476736; ECHO DDRC:$?\nline ^DDRC:2$\nend\n' "$c" "$c"
    printf 'probe %s-open-error\ncommand %s IF=/CONFIG/DDMISSING; ECHO DDRC:$?\nline ^DDRC:1$\nend\n' "$c" "$c"
    printf 'probe %s-legacy-syntax\ncommand %s BS 9; ECHO DDRC:$?\nline ^DDRC:2$\nend\n' "$c" "$c"
done > "$work/probes"
export D6FS_EXTRA_ARGS="-f /SYSTEM/EXEC/DDGCC:$DD_GCC_DXR:555:dxr -f /SYSTEM/EXEC/DDKCC:$DD_KCC_DXR:555:dxr -f /CONFIG/DDIN:$work/input.words:444:binwords -f /CONFIG/DDEXPECT:$work/slice.words:444:binwords -f /CONFIG/DDPATCH:$work/patched.words:444:binwords"
export EDCORE_EXTRA_PROBES="$work/probes" DSH_PROFILE=minimal
export EDCORE_DCS_PORT=${DD_DCS_PORT:-33967} EDCORE_GE_PORT=${DD_GE_PORT:-47967}
sha256sum "$DD_GCC_DXR" "$DD_KCC_DXR" "$SIMH_PDP6"
if [ "${DAIMOS_MACHINE:-pdp6}" = ka10 ]; then
    sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 64
else
    sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
fi
