#!/bin/sh
# Recover only from the completed native object comparison phase. Never
# import hosted reference bytes into the native BUILD directory.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_ARCHIVE_PREVIOUS_V1:?}" "${KCC_ARCHIVE_WORK_V1:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_RESUME_BOOT_V1:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCC_RESUME_DAS_V1:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1 KCC_RESUME_BOOT_V1 KCC_RESUME_DAS_V1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
old=$KCC_ARCHIVE_PREVIOUS_V1
work=$KCC_ARCHIVE_WORK_V1
echo "$work"
trap 'echo "Evidence: $work"' EXIT
# This exact failure occurred after all assembly recipes returned normally.
python3 - "$old/run/results.tsv" <<'PY'
from pathlib import Path
import sys
rows=[s.split('\t') for s in Path(sys.argv[1]).read_text().splitlines()]
assert len(rows)==49
assert sum(r[0]=='PASS' and r[1].startswith('reassemble-') for r in rows)==22
assert sum(r[0]=='PASS' and r[1].startswith('verify-') for r in rows)==25
assert rows[-1][:2]==['FAIL','verify-CCKIRWRITE-PARSE.DOBJ']
PY
# Require the stopped image's namespace and extents to be consistent.
# d6fsck reports a dirty shutdown, with exit status one, without repairs.
rc=0
d6fsck -n 4 -d "$old/boot/disk" > "$work/fsck-v1.log" 2>&1 || rc=$?
if [ "$rc" -ne 0 ]; then
    [ "$rc" -eq 1 ]
    [ "$(wc -l < "$work/fsck-v1.log")" -eq 2 ]
    grep -q '^d6fsck: selected superblock DIRTY:' "$work/fsck-v1.log"
    grep -q '^d6fsck: selected superblock .* state=DIRTY$' "$work/fsck-v1.log"
fi
mkdir -p "$work/fixtures/completed-v1"
cc -std=c99 -O2 -Wall -Wextra -I"$DAIMOS_REPO/tools/host" -o "$work/extract-path-v1" "$repo/tools/d6fs-extract-path-v1.c"
python3 - "$old" "$work" <<'PY'
import hashlib
from pathlib import Path
import subprocess
import sys
old, work = map(Path, sys.argv[1:])
fixtures = work/'fixtures'
completed = fixtures/'completed-v1'
source_names = [n for n in (old/'fixtures/completed-v1.list').read_text().splitlines() if n.endswith('.S')]
objects = [n[:-2]+'.DOBJ' for n in source_names]
assert len(source_names)==len(objects)==26
assert all((old/'reference-v1'/n).is_file() for n in objects)
with (work/'extract-v1.log').open('w') as log:
    for name in source_names+objects:
        output = completed/name
        subprocess.run([str(work/'extract-path-v1'), str(old/'boot/disk'), '/OPTION/SOURCE/KCC/BUILD/'+name, str(output)], check=True, stderr=log)
        reference = old/('fixtures/completed-v1' if name.endswith('.S') else 'reference-v1')/name
        assert output.read_bytes()==reference.read_bytes(), name
names=source_names+objects
(fixtures/'completed-v1.list').write_text('\n'.join(names)+'\n')
(fixtures/'completed-v1.sha256').write_text(''.join(hashlib.sha256((completed/n).read_bytes()).hexdigest()+'  '+str(completed/n)+'\n' for n in names))
(fixtures/'link-build-v3').symlink_to((old/'fixtures/link-build-v3').resolve())
print('PASS: 26 native assembly sources and 26 native objects extracted by absolute path and verified')
# Preserve the tested remainder of the original sequence. The only namespace
# change is the reference directory; the target names and MAKE graph stay.
s=(old/'probes').read_text()
start=s.index('probe archive-KCPP1.DARC\n')
assert s.count('probe archive-KCPP1.DARC\n')==1
prefix='probe recovery-cwd-v1\ncommand CD /OPTION/SOURCE/KCC; ECHO STATUS:$?\nline ^STATUS:0$\ntimeout 600\nend\n'
prefix+='probe verify-CCKIRWRITE-PARSE.DOBJ\ncommand CMP BUILD/CCKIRWRITE-PARSE.DOBJ /CONFIG/REF/CCKIRWRITE-PARSE.DOBJ; ECHO STATUS:$?\nline ^STATUS:0$\ntimeout 600\nend\n'
(work/'probes').write_text(prefix+s[start:].replace('/CONFIG/DOBJREF','/CONFIG/REF'))
PY
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits-v1.py" "$DAIMOS_REPO" "$work/probes"
export KCC_DOBJ_REF_V1=$old/reference-v1
DCS_PORT=${DCS_PORT:-33195} GE_PORT=${GE_PORT:-47195} python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$KCC_ORIGINAL_BUILD" "$work/fixtures" "$work" "$KCC_RESUME_RUNTIME" "$KCC_ASSIGNMENT_CANDIDATE_V1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
