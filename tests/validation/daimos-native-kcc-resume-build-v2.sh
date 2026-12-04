#!/bin/sh
# Continue from a verified, stopped v9 link replay. Never mutate its media.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_VERIFIED_REPLAY:?}" "${KCC_RECOVERED_FIXTURES:?}" "${KCC_ORIGINAL_BUILD:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
old=$KCC_VERIFIED_REPLAY
fixtures=$KCC_RECOVERED_FIXTURES
original=$KCC_ORIGINAL_BUILD
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-resume-build-v2.XXXXXX")
echo "$work"
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
# A successful byte comparison and normal return are prerequisites.
grep -q '^PASS[[:space:]]native-link-kcpp-v9[[:space:]]' "$old/run/results.tsv"
grep -q '^PASS[[:space:]]native-link-kcpp-cmp-v9[[:space:]]' "$old/run/results.tsv"
! grep -q '^FAIL' "$old/run/results.tsv"
sha256sum -c "$fixtures/completed-v1.sha256" > "$work/fixture-check.log"
# Re-seed clean media: the halted replay filesystem cannot be assumed
# bootable. Source and bootstrap files come from the original build log.
: "${KCC_RESUME_RUNTIME:?}"
DCS_PORT=${DCS_PORT:-33153} GE_PORT=${GE_PORT:-47153} \
    python3 "$repo/tests/validation/daimos-native-kcc-resume-media-v2.py" \
    "$original" "$fixtures" "$work" "$KCC_RESUME_RUNTIME" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
python3 - "$fixtures/completed-v1.list" "$work/probes" <<'PY'
from pathlib import Path
import sys
files=Path(sys.argv[1]).read_text().splitlines()
assert len(files)==23 and len(set(files))==23
p=Path(sys.argv[2])
with p.open('w') as f:
 def probe(name,cmd,extra='',timeout=600):
  assert len(cmd+'; ECHO STATUS:$?') <= 180,cmd
  f.write('probe '+name+'\ncommand '+cmd+'; ECHO STATUS:$?\nline ^STATUS:0$\n'+extra+'timeout '+str(timeout)+'\nend\n')
 probe('resume-cwd-v1','CD /OPTION/SOURCE/KCC')
 probe('resume-copy-kcpp-v1','CP /CONFIG/LINKTEST/KCPP.DXR BUILD/KCPP.DXR')
 probe('resume-verify-kcpp-v1','CMP /CONFIG/LINKTEST/HOST.DXR BUILD/KCPP.DXR')
 # The copy changes BUILD's directory mtime. Restore valid timestamps in
 # original dependency order, after verifying the seeded inventory.
 for i,name in enumerate(files):
  assert '/' not in name
  probe('resume-stat-%02d'%i,'STAT BUILD/'+name, 'contains TYPE 2\n')
 for i,name in enumerate(files+['KCPP.DXR']):
  probe('resume-touch-%02d'%i,'TOUCH BUILD/'+name)
 forbidden=''.join('not_contains MAKE: BUILD BUILD/'+name+'\n' for name in files+['KCPP.DXR'])
 probe('resume-dry-run-v1','MAKE -N NATIVE',forbidden+'not_contains RECIPE FAILED\n',3600)
 probe('resume-native-build-v1','MAKE NATIVE',forbidden+'not_contains RECIPE FAILED\nnot_contains Internal error\n',43200)
PY
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes-v1.sh" "$work/probes" 43200
s6text --decode "$original/boot/kcc-source-v2/DAIMOS.MK" "$work/daimos-staged-v1.mk"
python3 "$repo/tests/validation/daimos-native-kcc-assembly-probes-v1.py" "$work/daimos-staged-v1.mk" "$work/probes"
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-build-v2.ini" --pty-run "$original/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
