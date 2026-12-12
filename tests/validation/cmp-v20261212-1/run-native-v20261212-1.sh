#!/bin/sh
# Reuse the qualified PDP-6 fixture and read-only V28 observer.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${CMP_FIXTURE_BUILD:?}" \
  "${CMP_DSH_DXR:?}" "${CMP_BASE_DXR:?}" "${CMP_GCC_DXR:?}" \
  "${CMP_KCC_DXR:?}" "${SIMH_PDP6:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/cmp-native-v20261212-1.XXXXXX")
echo "CMP native evidence: $work"
python3 - "$work" <<'PY'
from pathlib import Path
import struct,sys
p=Path(sys.argv[1])
def put(name, words):
    p.joinpath(name+'.words').write_bytes(b''.join(struct.pack('<Q',v) for v in words))
base=list(range(1320))
base[0]=(1<<36)-1
put('a',base)
b=base[:]; b[16]=0; b[64]=(1<<36)-1; put('b',b)
put('short',base[:-1]); put('skip',[17,18]+base); put('empty',[])
PY
printf 'ABC\n' > "$work/text.txt"
printf '16 000000000020 000000000000\n64 000000000100 777777777777\n' > "$work/list.txt"
printf 'CMP: OPEN FAILED: /CONFIG/CMPNO\n' > "$work/error.txt"
for n in text list error; do s6text --encode "$work/$n.txt" "$work/$n.words"; done
{
    printf 'probe cmp-profile-old\ncommand CMPOLD /CONFIG/CMPA /CONFIG/CMPA; ECHO CMPRC:$?\nline ^CMPRC:0$\nend\n'
    for c in CMPGCC CMPKCC; do
        printf 'probe %s-profile\ncommand %s /CONFIG/CMPA /CONFIG/CMPA; ECHO CMPRC:$?\nline ^CMPRC:0$\nend\n' "$c" "$c"
        printf 'probe %s-differ\ncommand %s /CONFIG/CMPA /CONFIG/CMPB; ECHO CMPRC:$?\nline ^DIFFER WORD 16$\nline ^CMPRC:1$\nend\n' "$c" "$c"
        printf 'probe %s-short\ncommand %s /CONFIG/CMPA /CONFIG/CMPSHORT; ECHO CMPRC:$?\nline ^INPUT 2 EOF AT WORD 1319$\nline ^CMPRC:1$\nend\n' "$c" "$c"
        printf 'probe %s-list\ncommand %s -L /CONFIG/CMPA /CONFIG/CMPB > /TEMP/CMPOUT; ECHO CMPRC:$?\nline ^CMPRC:1$\nend\n' "$c" "$c"
        printf 'probe %s-list-exact\ncommand CMPOLD /TEMP/CMPOUT /CONFIG/CMPLIST; ECHO CMPRC:$?; RM /TEMP/CMPOUT\nline ^CMPRC:0$\nend\n' "$c"
        printf 'probe %s-silent\ncommand %s -S /CONFIG/CMPA /CONFIG/CMPB > /TEMP/CMPOUT; ECHO CMPRC:$?\nline ^CMPRC:1$\nend\n' "$c" "$c"
        printf 'probe %s-silent-empty\ncommand CMPOLD /TEMP/CMPOUT /CONFIG/CMPEMPTY; ECHO CMPRC:$?; RM /TEMP/CMPOUT\nline ^CMPRC:0$\nend\n' "$c"
        printf 'probe %s-skip\ncommand %s /CONFIG/CMPSKIP /CONFIG/CMPA 2 0; ECHO CMPRC:$?\nline ^CMPRC:0$\nend\n' "$c" "$c"
        printf 'probe %s-max-skip\ncommand %s /CONFIG/CMPEMPTY /CONFIG/CMPA 68719476735; ECHO CMPRC:$?\nline ^INPUT 1 EOF BEFORE SKIP 68719476735$\nline ^CMPRC:1$\nend\n' "$c" "$c"
        printf 'probe %s-overflow\ncommand %s /CONFIG/CMPA /CONFIG/CMPB 68719476736; ECHO CMPRC:$?\nline ^CMPRC:2$\nend\n' "$c" "$c"
        printf 'probe %s-stdin-first\ncommand ECHO ABC ! %s - /CONFIG/CMPTEXT; ECHO CMPRC:$?\nline ^CMPRC:0$\nend\n' "$c" "$c"
        printf 'probe %s-stdin-second\ncommand ECHO ABC ! %s /CONFIG/CMPTEXT -; ECHO CMPRC:$?\nline ^CMPRC:0$\nend\n' "$c" "$c"
        printf 'probe %s-stdin-skip\ncommand ECHO ABC ! %s - /CONFIG/CMPTEXT 1 1; ECHO CMPRC:$?\nline ^CMPRC:0$\nend\n' "$c" "$c"
        printf 'probe %s-stdin-double\ncommand %s - -; ECHO CMPRC:$?\nline ^CMPRC:2$\nend\n' "$c" "$c"
        printf 'probe %s-options-end\ncommand %s -- /CONFIG/CMPA /CONFIG/CMPA; ECHO CMPRC:$?\nline ^CMPRC:0$\nend\n' "$c" "$c"
        printf 'probe %s-bad-option\ncommand %s -Z /CONFIG/CMPA /CONFIG/CMPA; ECHO CMPRC:$?\nline ^CMPRC:2$\nend\n' "$c" "$c"
        printf 'probe %s-conflict\ncommand %s -LS /CONFIG/CMPA /CONFIG/CMPA; ECHO CMPRC:$?\nline ^CMPRC:2$\nend\n' "$c" "$c"
        printf 'probe %s-error\ncommand %s /CONFIG/CMPA /CONFIG/CMPNO 2> /TEMP/CMPERR; ECHO CMPRC:$?\nline ^CMPRC:2$\nend\n' "$c" "$c"
        printf 'probe %s-error-exact\ncommand CMPOLD /TEMP/CMPERR /CONFIG/CMPERROR; ECHO CMPRC:$?; RM /TEMP/CMPERR\nline ^CMPRC:0$\nend\n' "$c"
    done
} > "$work/probes"
export D6FS_EXTRA_ARGS="-f /SYSTEM/EXEC/CMPOLD:$CMP_BASE_DXR:555:dxr -f /SYSTEM/EXEC/CMPGCC:$CMP_GCC_DXR:555:dxr -f /SYSTEM/EXEC/CMPKCC:$CMP_KCC_DXR:555:dxr -f /CONFIG/CMPA:$work/a.words:444:binwords -f /CONFIG/CMPB:$work/b.words:444:binwords -f /CONFIG/CMPSHORT:$work/short.words:444:binwords -f /CONFIG/CMPSKIP:$work/skip.words:444:binwords -f /CONFIG/CMPEMPTY:$work/empty.words:444:binwords -f /CONFIG/CMPTEXT:$work/text.words:444:binwords -f /CONFIG/CMPLIST:$work/list.words:444:binwords -f /CONFIG/CMPERROR:$work/error.words:444:binwords"
export EDCORE_EXTRA_PROBES="$work/probes" EDCORE_PREBUILT_BUILD="$CMP_FIXTURE_BUILD"
export EDCORE_DSH_OVERRIDE="$CMP_DSH_DXR" DSH_PROFILE=minimal
export EDCORE_DCS_PORT=${CMP_DCS_PORT:-33965} EDCORE_GE_PORT=${CMP_GE_PORT:-47965}
sha256sum "$CMP_BASE_DXR" "$CMP_GCC_DXR" "$CMP_KCC_DXR" "$CMP_DSH_DXR" "$SIMH_PDP6" "$CMP_FIXTURE_BUILD/kcore.map"
sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
