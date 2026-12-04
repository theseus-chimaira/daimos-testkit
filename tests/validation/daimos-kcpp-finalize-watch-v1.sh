#!/bin/sh
# Replay only the preserved KCPP link, using the old MAKE and boot image.
# The watch is specific to the captured process table/slot layout. Do not
# treat a logical user-mode write at the same address as corruption.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCPP_LINK_FIXTURES_V1:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_CAPTURE_STOP=1 DAIMOS_HARNESS_FAIL_FAST=1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-kcpp-finalize-watch-v1.XXXXXX")
echo "$work"
trap 'echo "Evidence: $work"' EXIT
mkdir "$work/fixtures"
ln -s "$KCPP_LINK_FIXTURES_V1/completed-v1" "$work/fixtures/completed-v1"
ln -s "${KCPP_LINKER_BUILD_V1:?}" "$work/fixtures/link-build-v3"
sha256sum -c "$KCPP_LINK_FIXTURES_V1/completed-v1.sha256" > "$work/fixture-check.log"
grep -v '^KCPP.DXR$' "$KCPP_LINK_FIXTURES_V1/completed-v1.list" > "$work/fixtures/completed-v1.list"
grep -v '/KCPP.DXR$' "$KCPP_LINK_FIXTURES_V1/completed-v1.sha256" > "$work/fixtures/completed-v1.sha256"
python3 - "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$work/prepare-v1.py" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
s=s.replace("run(args)\nrun(['d6fsck'", "args += ['-f', '/CONFIG/REFERENCE.DXR:' + str(Path(os.environ['KCPP_LINK_FIXTURES_V1']) / 'HOST.DXR') + ':644:binwords']\nrun(args)\nrun(['d6fsck'",1)
s=s.replace("(boot / 'resume-assignment-v1.ini').write_text(ini)","ini = ini.replace('\\nexit\\n', '\\necho SNAPSHOT-BEGIN-V2\\nexamine 0-777777\\necho SNAPSHOT-END-V2\\nexit\\n')\n(boot / 'resume-finalize-v2.ini').write_text(ini)")
Path(sys.argv[2]).write_text(s)
PY
DCS_PORT=${DCS_PORT:-33181} GE_PORT=${GE_PORT:-47181} python3 "$work/prepare-v1.py" "$KCC_ORIGINAL_BUILD" "$work/fixtures" "$work" "$KCC_RESUME_RUNTIME" "$KCC_ASSIGNMENT_CANDIDATE_V1" > "$work/prepare.log" 2>&1 || { tail -5 "$work/prepare.log"; exit 1; }
python3 - "$work" <<'PY'
import sys
from pathlib import Path
w=Path(sys.argv[1])
s=(w/'boot/resume-finalize-v2.ini').read_text()
# Known normal writes in the exact boot-stack269-v1 image. The table base
# check avoids boot-time loads; a set UAREA flag avoids logical aliases.
s=s.replace('\ngo 020\n','\nset cpu history=8192\nbreak -w 51113\ngo 020\n:check\nif 25717!=51074 goto resume\nif 51113&400000!=0 goto resume\nif 51113=0 goto resume\n'+''.join('if PC='+pc+' goto resume\n' for pc in ['124','21100','1171','21210','21212','16140','14700','14351','13770','14575'])+'echo PHYSICAL-DESCRIPTOR-INVALID-V4\nshow cpu history=2048\n',1)
s=s.replace('\nexit\n','\nexit\n:resume\ngo\ngoto check\n',1)
(w/'boot/watch-v1.ini').write_text(s)
files=(w/'fixtures/completed-v1.list').read_text().splitlines()
with (w/'probes').open('w') as f:
 def probe(n,c,extra='',timeout=600):
  f.write('probe '+n+'\ncommand '+c+'; ECHO STATUS:$?\nline ^STATUS:0$\n'+extra+'timeout '+str(timeout)+'\nend\n')
 probe('cwd','CD /OPTION/SOURCE/KCC')
 probe('dir-create','TOUCH BUILD/RESUME.V1')
 probe('dir-remove','RM BUILD/RESUME.V1')
 for i,n in enumerate(files):probe('touch-%02d'%i,'TOUCH BUILD/'+n)
 forbidden=''.join('not_contains MAKE: BUILD BUILD/'+n+'\n' for n in files)
 probe('dry','MAKE -N BUILD/KCPP.DXR',forbidden+'contains MAKE: BUILD BUILD/KCPP.DXR\n',3600)
 probe('link','MAKE BUILD/KCPP.DXR',forbidden,3600)
 probe('cmp','CMP BUILD/KCPP.DXR /CONFIG/REFERENCE.DXR')
PY
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/watch-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
