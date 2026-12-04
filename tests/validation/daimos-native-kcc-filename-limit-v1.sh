#!/bin/sh
# Test the production stager's early component limit, including suffix rules.
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/daimos-kcc-filename-limit-v1.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
mkdir "$w/source"
touch "$w/source/cc.c" "$w/source/cc.h"
# A converter must not execute until all generated names pass preflight.
cat > "$w/converter" <<'CONVERTER'
#!/bin/sh
echo 'CONVERTER_REACHED'
exit 41
CONVERTER
chmod +x "$w/converter"
for stem in ABCDEFGHIJKLMNOPQRS ABCDEFGHIJKLMNOPQRST; do
    printf 'BUILD/%s.S: CC.C\n\t@KCC -S -O $@ CC.C\n' "$stem" > "$w/source/daimos.mk"
    rc=0
    sh "$DAIMOS_REPO/scripts/stage-kcc-sources-v1.sh" "$w/source" "$w/out" "$w/converter" "$w/converter" "$DAIMOS_REPO" "$w/native" > "$w/log" 2>&1 || rc=$?
    case $stem in
        ABCDEFGHIJKLMNOPQRS)
            test "$rc" -eq 41
            grep -q '^CONVERTER_REACHED$' "$w/log";;
        *)
            test "$rc" -ne 0
            grep -q '^Native KCC filename exceeds 24 characters: ABCDEFGHIJKLMNOPQRST.DOBJ$' "$w/log"
            ! grep -q CONVERTER_REACHED "$w/log";;
    esac
done
# Also check an explicit overlong dependency on a continued line.
printf 'BUILD/A.DARC: BUILD/A.DOBJ \\\n    BUILD/ABCDEFGHIJKLMNOPQRST.DOBJ\n' > "$w/source/daimos.mk"
rc=0
sh "$DAIMOS_REPO/scripts/stage-kcc-sources-v1.sh" "$w/source" "$w/out" "$w/converter" "$w/converter" "$DAIMOS_REPO" "$w/native" > "$w/log" 2>&1 || rc=$?
test "$rc" -ne 0
grep -q '^Native KCC filename exceeds 24 characters: ABCDEFGHIJKLMNOPQRST.DOBJ$' "$w/log"
! grep -q CONVERTER_REACHED "$w/log"
echo 'PASS: native filename 24-character boundary, implicit suffix and continued dependency'
