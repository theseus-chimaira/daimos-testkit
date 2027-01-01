#!/bin/sh
# Native HEAD record and logical-character prefix checks using DSH.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${HEAD_GCC_DXR:?}" "${HEAD_KCC_DXR:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/head-native.XXXXXX")
echo "HEAD native evidence: $work"
python3 - "$work/input.words" <<'PY'
import struct,sys
with open(sys.argv[1], 'wb') as out:
    for line in ['ABABA','BETA','AAA']:
        out.write(struct.pack('<Q',(1<<30)|len(line)))
        for i in range(0,len(line),6):
            out.write(struct.pack('<Q',sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(line[i:i+6]))))
PY
for c in HEADGCC HEADKCC; do
    printf 'probe %s-records\ncommand %s -N 2 /CONFIG/HEADIN; ECHO STATUS:$?\nline ^ABABA$\nline ^BETA$\nline ^STATUS:0$\nend\n' "$c" "$c"
    printf 'probe %s-character-prefix\ncommand %s -C 3 /CONFIG/HEADIN > /CONFIG/HEADOUT; ECHO STATUS:$?; CAT /CONFIG/HEADOUT\nline ^STATUS:0$\nline ^ABA$\nend\n' "$c" "$c"
    printf 'probe %s-character-boundary\ncommand %s -C 7 /CONFIG/HEADIN > /CONFIG/HEADOUT; ECHO STATUS:$?; CAT /CONFIG/HEADOUT\nline ^STATUS:0$\nline ^ABABA$\nline ^B$\nend\n' "$c" "$c"
    printf 'probe %s-positional\ncommand %s 1 /CONFIG/HEADIN; ECHO STATUS:$?\nline ^ABABA$\nline ^STATUS:0$\nend\n' "$c" "$c"
    printf 'probe %s-stdin\ncommand %s -N 1 < /CONFIG/HEADIN; ECHO STATUS:$?\nline ^ABABA$\nline ^STATUS:0$\nend\n' "$c" "$c"
    printf 'probe %s-multiple\ncommand %s -N 1 /CONFIG/HEADIN /CONFIG/HEADIN; ECHO STATUS:$?\nline ^==> /CONFIG/HEADIN <==$\nline ^ABABA$\nline ^==> /CONFIG/HEADIN <==$\nline ^ABABA$\nline ^STATUS:0$\nend\n' "$c" "$c"
    printf 'probe %s-zero\ncommand %s -N 0 /CONFIG/HEADIN; ECHO STATUS:$?\nline ^STATUS:0$\nend\n' "$c" "$c"
    printf 'probe %s-invalid\ncommand %s -C X /CONFIG/HEADIN; ECHO STATUS:$?\nline ^STATUS:1$\nend\n' "$c" "$c"
    printf 'probe %s-missing\ncommand %s -N 1 /CONFIG/HEADMISS; ECHO STATUS:$?\nline ^STATUS:1$\nend\n' "$c" "$c"
done > "$work/probes"
export D6FS_EXTRA_ARGS="${D6FS_EXTRA_ARGS:-} -f /SYSTEM/EXEC/HEADGCC:$HEAD_GCC_DXR:555:dxr -f /SYSTEM/EXEC/HEADKCC:$HEAD_KCC_DXR:555:dxr -f /CONFIG/HEADIN:$work/input.words:444:binwords"
export EDCORE_EXTRA_PROBES="$work/probes" DSH_PROFILE=minimal
sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
