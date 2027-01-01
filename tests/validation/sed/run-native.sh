#!/bin/sh
# Run the actual SED binaries using the existing native DSH probe runner.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${SED_GCC_DXR:?}" "${SED_KCC_DXR:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
work=$(mktemp -d "$TMPDIR/sed-native.XXXXXX")
echo "SED native evidence: $work"
python3 - "$work" <<'PY'
import struct,sys
from pathlib import Path
for name, lines in [('input',['ABABA','BETA','AAA']),('script',['# COMMENT','S/A/X/','S/B/Y/'])]:
    words=[]
    for line in lines:
        words.append((1<<30)|len(line))
        for i in range(0,len(line),6):
            words.append(sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(line[i:i+6])))
    (Path(sys.argv[1])/(name+'.words')).write_bytes(b''.join(struct.pack('<Q',v) for v in words))
PY
for c in SEDGCC SEDKCC; do
    printf 'probe %s-first\ncommand %s "S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETX$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-second\ncommand %s "S/A/X/2" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABXBA$\nline ^BETA$\nline ^AXA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-number\ncommand %s -N "2=" /CONFIG/SEDIN; ECHO SRC:$?\nline ^2$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-global\ncommand %s "S/A/X/G" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBXBX$\nline ^BETX$\nline ^XXX$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-ampersand\ncommand %s "S/A/X&Y/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XAYBABA$\nline ^BETXAY$\nline ^XAYAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf '%s\n' "probe $c-capture" "command $c 'S/\(A\)B/\1X/' /CONFIG/SEDIN; ECHO SRC:\$?" 'line ^AXABA$' 'line ^BETA$' 'line ^AAA$' 'line ^SRC:0$' end
    printf '%s\n' "probe $c-escaped-ampersand" "command $c 'S/A/\&/' /CONFIG/SEDIN; ECHO SRC:\$?" 'line ^&BABA$' 'line ^BET&$' 'line ^&AA$' 'line ^SRC:0$' end
    printf '%s\n' "probe $c-invalid-group" "command $c 'S/A/\1/' /CONFIG/SEDIN; ECHO SRC:\$?" 'line ^SRC:2$' end
    printf '%s\n' "probe $c-escaped-delimiter" "command $c 'S/A/X\/Y/' /CONFIG/SEDIN; ECHO SRC:\$?" 'line ^X/YBABA$' 'line ^BETX/Y$' 'line ^X/YAA$' 'line ^SRC:0$' end
    printf 'probe %s-address\ncommand %s "2S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^BETX$\nline ^AAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-range\ncommand %s "2,3S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^BETX$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-negation\ncommand %s "2!S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETA$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-regex-address\ncommand %s "/^A/S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETA$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-regex-negation\ncommand %s "/B/!S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^BETA$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-number-regex-range\ncommand %s "1,/BETA/S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETX$\nline ^AAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-regex-number-range\ncommand %s "/^A/,2S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETX$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-regex-range\ncommand %s "/^A/,/BETA/S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETX$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-last\ncommand %s '"'"'$S/A/X/'"'"' /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^BETA$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-last-multiple\ncommand %s '"'"'$S/A/X/'"'"' /CONFIG/SEDIN /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^BETA$\nline ^AAA$\nline ^ABABA$\nline ^BETA$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-multiple-expressions\ncommand %s -E "S/A/X/" -E "S/B/Y/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XYABA$\nline ^YETX$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-independent-addresses\ncommand %s -E "1,2S/A/X/" -E "2,3S/A/Y/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETX$\nline ^YAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-delete\ncommand %s -E "2D" -E "S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-print\ncommand %s -N "2P" /CONFIG/SEDIN; ECHO SRC:$?\nline ^BETA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-quit\ncommand %s "1Q" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-transliterate\ncommand %s "Y/AB/XY/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XYXYX$\nline ^YETX$\nline ^XXX$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-script\ncommand %s -F /CONFIG/SEDSCRIPT /CONFIG/SEDIN; ECHO SRC:$?\nline ^XYABA$\nline ^YETX$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-semicolon\ncommand %s "S/A/X/;S/B/Y/;3D" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XYABA$\nline ^YETX$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-semicolon-literal\ncommand %s "S/A/X;Y/;S/B/Z/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^X;YZABA$\nline ^ZETX;Y$\nline ^X;YAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-append\ncommand %s "2A EXTRA" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^BETA$\nline ^EXTRA$\nline ^AAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-insert\ncommand %s "2I EXTRA" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^EXTRA$\nline ^BETA$\nline ^AAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-change\ncommand %s "2C EXTRA" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^EXTRA$\nline ^AAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-change-range\ncommand %s "1,2C EXTRA" /CONFIG/SEDIN; ECHO SRC:$?\nline ^EXTRA$\nline ^AAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-hold-get\ncommand %s "1H;2G" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^AAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-hold-exchange\ncommand %s "1H;2X;3G" /CONFIG/SEDIN; ECHO SRC:$?\nline ^ABABA$\nline ^BETA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-regex\ncommand %s -N "S/^A.*/X/P" /CONFIG/SEDIN; ECHO SRC:$?\nline ^X$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-quiet-substitution\ncommand %s -N "S/A/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-substitution-print\ncommand %s -N "S/A/X/P;S/X/Z/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^XBABA$\nline ^BETX$\nline ^XAA$\nline ^SRC:0$\nend\n' "$c" "$c"
    printf 'probe %s-missing-delimiter\ncommand %s "S/A/X" /CONFIG/SEDIN; ECHO SRC:$?\nline ^SRC:2$\nend\n' "$c" "$c"
    printf 'probe %s-invalid\ncommand %s "S/[/X/" /CONFIG/SEDIN; ECHO SRC:$?\nline ^SRC:2$\nend\n' "$c" "$c"
    printf 'probe %s-missing\ncommand %s "S/A/X/" /CONFIG/SEDMISSING; ECHO SRC:$?\nline ^SRC:1$\nend\n' "$c" "$c"
done > "$work/probes"
export D6FS_EXTRA_ARGS="-f /SYSTEM/EXEC/SEDGCC:$SED_GCC_DXR:555:dxr -f /SYSTEM/EXEC/SEDKCC:$SED_KCC_DXR:555:dxr -f /CONFIG/SEDIN:$work/input.words:444:binwords -f /CONFIG/SEDSCRIPT:$work/script.words:444:binwords"
export EDCORE_EXTRA_PROBES="$work/probes" DSH_PROFILE=minimal
if [ "${DAIMOS_MACHINE:-pdp6}" = ka10 ]; then
    sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 64
else
    sh "$here/../daimos-edcore-dsh-live-20261206-v4.sh" gcc off 96
fi
