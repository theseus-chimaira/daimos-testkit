#!/bin/sh
# Repack an explicitly supplied, qualified PDP-6 kernel/DSH fixture.
# CATV1 is a test-only name; no production executable or media is changed.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${CAT_DXR:?}" \
  "${CAT_FIXTURE_BUILD:?}" "${CAT_DSH_DXR:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/cat-native-v20261212-1.XXXXXX")
echo "CAT native evidence: $work"
printf 'ABC\n\n' > "$work/a.txt"
printf '\nDEF\n' > "$work/b.txt"
printf '     1 ABC$\n$\n     2 DEF$\n' > "$work/expected.txt"
printf '     1 PIPE$\n' > "$work/pipe.txt"
printf 'CAT: INVALID OPTION: \n' > "$work/error.txt"
python3 - "$work" <<'PY'
import pathlib, struct, sys
p = pathlib.Path(sys.argv[1])
p.joinpath('raw.words').write_bytes(b''.join(struct.pack('<Q', x) for x in [0, (1 << 36)-1, 0o123456701234]))
p.joinpath('long.txt').write_text('A'*1000+'\n', encoding='ascii')
p.joinpath('longout.txt').write_text('A'*1000+'$\n', encoding='ascii')
PY
for f in a b expected pipe long longout error; do
    s6text --encode "$work/$f.txt" "$work/$f.words"
done
cat > "$work/probes" <<'EOF'
probe cat-console-default
command CATV1 /CONFIG/CATVA; ECHO CATSTATUS:$?
line ^ABC$
line ^CATSTATUS:0$
end
probe cat-formatted-console
command CATV1 -BENS /CONFIG/CATVA /CONFIG/CATVB; ECHO CATSTATUS:$?
line ^[ ]*1 ABC\$$
line ^\$$
line ^[ ]*2 DEF\$$
line ^CATSTATUS:0$
end
probe cat-formatted-file
command CATV1 -BENS /CONFIG/CATVA /CONFIG/CATVB > /TEMP/CATF; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-formatted-cmp
command CMP /TEMP/CATF /CONFIG/CATVE; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-raw-default
command CATV1 /CONFIG/CATVR > /TEMP/CATR; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-raw-cmp
command CMP /TEMP/CATR /CONFIG/CATVR; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-explicit-raw
command CATV1 -R /CONFIG/CATVR > /TEMP/CATR2; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-explicit-raw-cmp
command CMP /TEMP/CATR2 /CONFIG/CATVR; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-sixbit-copy
command CATV1 -6 /CONFIG/CATVA > /TEMP/CAT6; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-sixbit-cmp
command CMP /TEMP/CAT6 /CONFIG/CATVA; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-pipe
command ECHO PIPE ! CATV1 -NE - > /TEMP/CATP; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-pipe-cmp
command CMP /TEMP/CATP /CONFIG/CATVP; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-long
command CATV1 -E /CONFIG/CATVL > /TEMP/CATL; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-long-cmp
command CMP /TEMP/CATL /CONFIG/CATVO; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-invalid-option
command CATV1 -Z; ECHO CATSTATUS:$?
line ^CATSTATUS:1$
end
probe cat-error-redirection
command CATV1 -Z 2> /TEMP/CATERR; ECHO CATSTATUS:$?
line ^CATSTATUS:1$
end
probe cat-error-cmp
command CMP /TEMP/CATERR /CONFIG/CATVX; ECHO CATSTATUS:$?
line ^CATSTATUS:0$
end
probe cat-mode-conflict
command CATV1 -R6; ECHO CATSTATUS:$?
line ^CATSTATUS:1$
end
probe cat-raw-terminal
command CATV1 -R /CONFIG/CATVR; ECHO CATSTATUS:$?
line ^CATSTATUS:1$
end
probe cat-open-error-continue
command CATV1 /CONFIG/CAT-NOFILE /CONFIG/CATVA; ECHO CATSTATUS:$?
line ^ABC$
line ^CATSTATUS:1$
end
probe cat-invalid-record
command CATV1 -6 /CONFIG/CATVR; ECHO CATSTATUS:$?
line ^CATSTATUS:1$
end
EOF
export D6FS_EXTRA_ARGS="-f /SYSTEM/EXEC/CATV1:$CAT_DXR:555:dxr -f /CONFIG/CATVA:$work/a.words:444:binwords -f /CONFIG/CATVB:$work/b.words:444:binwords -f /CONFIG/CATVE:$work/expected.words:444:binwords -f /CONFIG/CATVP:$work/pipe.words:444:binwords -f /CONFIG/CATVR:$work/raw.words:444:binwords -f /CONFIG/CATVL:$work/long.words:444:binwords -f /CONFIG/CATVO:$work/longout.words:444:binwords -f /CONFIG/CATVX:$work/error.words:444:binwords"
export EDCORE_EXTRA_PROBES="$work/probes" EDCORE_PREBUILT_BUILD="$CAT_FIXTURE_BUILD"
export EDCORE_DSH_OVERRIDE="$CAT_DSH_DXR" DSH_PROFILE=minimal
export EDCORE_DCS_PORT=${CAT_DCS_PORT:-33789} EDCORE_GE_PORT=${CAT_GE_PORT:-47789}
sha256sum "$CAT_DXR" "$CAT_DSH_DXR"
sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
