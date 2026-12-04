#!/bin/sh
# Continue with a corrected compiler and unchanged recovered units.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KGEN_VERIFIED_REPLAY_V2:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCC_RECOVERED_FIXTURES:?}" "${KCC_ORIGINAL_BUILD:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
old=$KGEN_VERIFIED_REPLAY_V2
fixtures=$KCC_RECOVERED_FIXTURES
original=$KCC_ORIGINAL_BUILD
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-resume-assignment-v1.XXXXXX")
echo "$work"
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
# A successful byte comparison and normal return are prerequisites.
grep -q '^PASS[[:space:]]native-kgen-cceval-v1[[:space:]]' "$old/run/results.tsv"
grep -q '^PASS[[:space:]]native-kgen-cceval-stat-v1[[:space:]]' "$old/run/results.tsv"
! grep -q '^FAIL' "$old/run/results.tsv"
sha256sum -c "$fixtures/completed-v1.sha256" > "$work/fixture-check.log"
# Re-seed clean media: the halted replay filesystem cannot be assumed
# bootable. Source and bootstrap files come from the original build log.
: "${KCC_RESUME_RUNTIME:?}"
DCS_PORT=${DCS_PORT:-33161} GE_PORT=${GE_PORT:-47161} \
    python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" \
    "$original" "$fixtures" "$work" "$KCC_RESUME_RUNTIME" "$KCC_ASSIGNMENT_CANDIDATE_V1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
python3 - "$fixtures/completed-v1.list" "$work/probes" <<'PY'
from pathlib import Path
import sys
files=Path(sys.argv[1]).read_text().splitlines()
assert len(files)==13 and len(set(files))==13
p=Path(sys.argv[2])
with p.open('w') as f:
 def probe(name,cmd,extra='',timeout=600):
  assert len(cmd+'; ECHO STATUS:$?') <= 180,cmd
  f.write('probe '+name+'\ncommand '+cmd+'; ECHO STATUS:$?\nline ^STATUS:0$\n'+extra+'timeout '+str(timeout)+'\nend\n')
 probe('resume-cwd-v1','CD /OPTION/SOURCE/KCC')
 # mkd6fs seeds directory timestamps as zero. A real creation/removal
 # updates BUILD before restoring its recovered children in order.
 probe('resume-dir-create-v1','TOUCH BUILD/RESUME.V1')
 probe('resume-dir-remove-v1','RM BUILD/RESUME.V1')
 probe('resume-dir-stat-v1','STAT BUILD','not_contains MTIME 000000000000\n')
 # Restore timestamps in dependency order after verifying seeded files.
 for i,name in enumerate(files):
  assert '/' not in name
  probe('resume-stat-%02d'%i,'STAT BUILD/'+name, 'contains TYPE 2\n')
 for i,name in enumerate(files):
  probe('resume-touch-%02d'%i,'TOUCH BUILD/'+name)
 forbidden=''.join('not_contains MAKE: BUILD BUILD/'+name+'\n' for name in files)
 probe('resume-dry-run-v1','MAKE -N NATIVE',forbidden+'not_contains RECIPE FAILED\n',3600)
 probe('resume-native-build-v1','MAKE NATIVE',forbidden+'not_contains RECIPE FAILED\nnot_contains Internal error\n',43200)
PY
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes-v1.sh" "$work/probes" 43200
s6text --decode "$KCC_ASSIGNMENT_CANDIDATE_V1/staged-v1/DAIMOS.MK" "$work/daimos-staged-v1.mk"
python3 "$repo/tests/validation/daimos-native-kcc-assembly-probes-v1.py" "$work/daimos-staged-v1.mk" "$work/probes"
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$original/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
