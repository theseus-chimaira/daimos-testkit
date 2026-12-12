#!/bin/sh
# Reuse the read-only V28 VM/stack observer, bound to ordinary CAT DXRs.
# No change to the guest kernel, Policy or program images.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${CAT_FIXTURE_BUILD:?}" \
  "${CAT_DSH_DXR:?}" "${CAT_BASE_DXR:?}" "${CAT_GCC_DXR:?}" \
  "${CAT_KCC_DXR:?}" "${SIMH_PDP6:? observer simulator required}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/cat-profile-media-v20261212-2.XXXXXX")
echo "CAT profile media: $work"
python3 - "$work" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
records = ['A'*1000] + [str(i).zfill(3)+' '+('B'*96) for i in range(64)]
p.joinpath('input.txt').write_text(''.join(x+'\n' for x in records), encoding='ascii')
p.joinpath('numbered.txt').write_text(''.join('%6d %s$\n' % (i, x) for i, x in enumerate(records, 1)), encoding='ascii')
PY
for f in input numbered; do
    s6text --encode "$work/$f.txt" "$work/$f.words"
done
{
    n=0
    for spec in 'CATOLD' 'CATGCC' 'CATGCC -6' 'CATGCC -NE' \
                'CATKCC' 'CATKCC -6' 'CATKCC -NE'; do
        n=$((n+1))
        case "$spec" in *-NE) expect=CATPN ;; *) expect=CATPI ;; esac
        printf 'probe cat-profile-%s\n' "$n"
        printf 'command %s /CONFIG/CATPI > /TEMP/CATP%s; ECHO CATRC:$?\n' "$spec" "$n"
        printf 'line ^CATRC:0$\nend\n'
        printf 'probe cat-profile-cmp-%s\n' "$n"
        # /TEMP is a 4096-word MEMFS in this fixture. Reclaim each result
        # before the next run to avoid measuring capacity exhaustion.
        printf 'command CMP /TEMP/CATP%s /CONFIG/%s; ECHO CMPRC:$?; RM /TEMP/CATP%s; ECHO RMRC:$?\n' "$n" "$expect" "$n"
        printf 'line ^CMPRC:0$\nline ^RMRC:0$\nend\n'
    done
} > "$work/probes"
export D6FS_EXTRA_ARGS="-f /SYSTEM/EXEC/CATOLD:$CAT_BASE_DXR:555:dxr -f /SYSTEM/EXEC/CATGCC:$CAT_GCC_DXR:555:dxr -f /SYSTEM/EXEC/CATKCC:$CAT_KCC_DXR:555:dxr -f /CONFIG/CATPI:$work/input.words:444:binwords -f /CONFIG/CATPN:$work/numbered.words:444:binwords"
export EDCORE_EXTRA_PROBES="$work/probes" EDCORE_PREBUILT_BUILD="$CAT_FIXTURE_BUILD"
export EDCORE_DSH_OVERRIDE="$CAT_DSH_DXR" DSH_PROFILE=minimal
export EDCORE_DCS_PORT=${CAT_DCS_PORT:-33961} EDCORE_GE_PORT=${CAT_GE_PORT:-47961}
sha256sum "$CAT_BASE_DXR" "$CAT_GCC_DXR" "$CAT_KCC_DXR" "$CAT_DSH_DXR" "$SIMH_PDP6" "$CAT_FIXTURE_BUILD/kcore.map"
sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
