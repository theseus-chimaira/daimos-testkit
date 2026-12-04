#!/bin/sh
# Resume after correcting native generated names. Do not restage C or
# deploy another MAKE/DSH: retain the frozen bootstrap and source bytes.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_FILENAME_PREVIOUS_V1:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_RESUME_BOOT_V1:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCC_RESUME_DAS_V1:?}" "${KCC_FILENAME_REFERENCES_V1:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1 KCC_RESUME_BOOT_V1 KCC_RESUME_DAS_V1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
old=$KCC_FILENAME_PREVIOUS_V1
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-filename-resume-v1.XXXXXX")
echo "$work"
trap 'echo "Evidence: $work"' EXIT
rc=0
d6fsck -n 4 -d "$old/boot/disk" > "$work/fsck-v1.log" 2>&1 || rc=$?
if [ "$rc" -ne 0 ]; then
    [ "$rc" -eq 1 ]
    [ "$(wc -l < "$work/fsck-v1.log")" -eq 2 ]
    grep -q '^d6fsck: selected superblock DIRTY:' "$work/fsck-v1.log"
    grep -q '^d6fsck: selected superblock .* state=DIRTY$' "$work/fsck-v1.log"
fi
mkdir -p "$work/fixtures/completed-v1" "$work/reference-v1" "$work/candidate-v1"
cc -std=c99 -O2 -Wall -Wextra -I"$DAIMOS_REPO/tools/host" -o "$work/extract-path-v1" "$repo/tools/d6fs-extract-path-v1.c"
cp -a "$KCC_ASSIGNMENT_CANDIDATE_V1/staged-v1" "$work/candidate-v1/"
ln -s "$KCC_ASSIGNMENT_CANDIDATE_V1/bootstrap-v1" "$work/candidate-v1/bootstrap-v1"
s6text --decode "$KCC_ASSIGNMENT_CANDIDATE_V1/staged-v1/DAIMOS.MK" "$work/original-v1.mk"
python3 - "$old" "$work" "$KCC_FILENAME_REFERENCES_V1" "$DAIMOS_REPO/../kcc/daimos.mk" <<'PY'
import hashlib,re,struct,subprocess,sys
from pathlib import Path
old,work,refs,authoritative=map(Path,sys.argv[1:]); fixtures=work/'fixtures'; dst=fixtures/'completed-v1'
rows=[l.split('\t') for l in (old/'run/results.tsv').read_text().splitlines()]
assert sum(r[0]=='PASS' for r in rows)==139 and rows[-1][:2]==['FAIL','resume-native-build-v1']
assert any(r[:2]==['PASS','kcpp-compare-v1'] for r in rows)
assert 'kopt: cannot create BUILD/DAIMOS-CHAIN-PARSE-V63Y.S' in (old/'run/simh.log').read_text()
s=(work/'original-v1.mk').read_text(); rename={'DAIMOS-CHAIN-PARSE-V63Y':'CHAIN-PARSE-V63Y','DAIMOS-CHAIN-GEN-V67C':'CHAIN-GEN-V67C'}
for a,b in rename.items():
    assert s.count('BUILD/'+a)==2 and ('BUILD/'+b) in authoritative.read_text()
    s=s.replace('BUILD/'+a,'BUILD/'+b)
# Check explicit targets/dependencies and implicit object names.
components=set(re.findall(r'BUILD/([A-Z0-9.-]+)',s)); components|={n[:-2]+'.DOBJ' for n in components if n.endswith('.S')}
assert all(len(n)<=24 for n in components)
(work/'native-v1.mk').write_text(s)
print('PASS: all %d generated names fit D6FS' % len(components))
subprocess.run(['s6text','--encode',str(work/'native-v1.mk'),str(work/'candidate-v1/staged-v1/DAIMOS.MK')],check=True)
original=old/'fixtures/completed-v1'
names=(old/'fixtures/completed-v1.list').read_text().splitlines()
archives=[r[1][7:] for r in rows if r[0]=='PASS' and r[1].startswith('verify-') and r[1].endswith('.DARC')]
assert len(names)==52 and len(archives)==7
names+=archives+['KCPP.DXR','CCVLA-PARSE.S','CCVLA-PARSE.DOBJ','KPARSE5.DARC']
assert len(names)==63 and len(set(names))==63
with (work/'extract-v1.log').open('w') as log:
    for n in names:
        subprocess.run([str(work/'extract-path-v1'),str(old/'boot/disk'),'/OPTION/SOURCE/KCC/BUILD/'+n,str(dst/n)],stderr=log,check=True)
        ref=original/n if (original/n).is_file() else refs/n
        if ref.is_file(): assert (dst/n).read_bytes()==ref.read_bytes(),n
# Independently verify the newly completed native CCVLA and its archive.
packed=(dst/'CCVLA-PARSE.S').read_bytes()
source=bytes((w>>shift)&127 for (w,) in struct.iter_unpack('<Q',packed) for shift in (29,22,15,8,1)).rstrip(b'\0')
(work/'CCVLA-PARSE.s').write_bytes(source)
ref=work/'reference-v1'
subprocess.run(['das','-C','-O',str(ref/'CCVLA-PARSE.DOBJ'),str(work/'CCVLA-PARSE.s')],check=True)
assert (ref/'CCVLA-PARSE.DOBJ').read_bytes()==(dst/'CCVLA-PARSE.DOBJ').read_bytes()
subprocess.run(['darc','-o',str(ref/'KPARSE5.DARC'),str(ref/'CCVLA-PARSE.DOBJ')],check=True)
assert (ref/'KPARSE5.DARC').read_bytes()==(dst/'KPARSE5.DARC').read_bytes()
# Touch sources before objects before archives before KCPP.
names=sorted(names,key=lambda n:('.S','.DOBJ','.DARC','.DXR').index(Path(n).suffix))
(fixtures/'completed-v1.list').write_text('\n'.join(names)+'\n')
(fixtures/'completed-v1.sha256').write_text(''.join(hashlib.sha256((dst/n).read_bytes()).hexdigest()+'  '+str(dst/n)+'\n' for n in names))
(fixtures/'link-build-v3').symlink_to((old/'fixtures/link-build-v3').resolve())
print('PASS: 63 retained native files; CCVLA object/archive exact')
with (work/'probes').open('w') as f:
    def probe(n,cmd,extra='',timeout=600):
        f.write(f'probe {n}\ncommand {cmd}; ECHO STATUS:$?\nline ^STATUS:0$\n{extra}timeout {timeout}\nend\n')
    probe('cwd-v1','CD /OPTION/SOURCE/KCC')
    # Seeded directory mtimes are zero: restore the directory first,
    # before the dependency-ordered TOUCH operations on its children.
    probe('resume-dir-create-v1','TOUCH BUILD/RESUME.V1')
    probe('resume-dir-remove-v1','RM BUILD/RESUME.V1')
    probe('resume-dir-stat-v1','STAT BUILD','not_contains MTIME 000000000000\n')
    for n in names: probe('touch-'+n,'TOUCH BUILD/'+n)
    forbidden=''.join('not_line ^MAKE: BUILD BUILD/'+n.replace('.',r'\.')+'$\n' for n in names)
    probe('native-dry-v1','MAKE -N NATIVE',forbidden+'contains MAKE: BUILD BUILD/CHAIN-PARSE-V63Y.S\n',3600)
    probe('native-resume-v1','MAKE NATIVE',''.join('not_line ^MAKE: BUILD BUILD/'+n.replace('.',r'\.')+'$\n' for n in names if n.startswith('KCPP') or n in ('CC-CPP.DOBJ','CCPP.DOBJ'))+'not_contains RECIPE FAILED\n',43200)
PY
# Confirm the only staged file change is the makefile name correction.
python3 - "$KCC_ASSIGNMENT_CANDIDATE_V1/staged-v1" "$work/candidate-v1/staged-v1" <<'PY'
from pathlib import Path
import sys
x,y=map(Path,sys.argv[1:]); a={p.relative_to(x):p for p in x.rglob('*') if p.is_file()}; b={p.relative_to(y):p for p in y.rglob('*') if p.is_file()}; assert a.keys()==b.keys(); assert [str(n) for n in a if a[n].read_bytes()!=b[n].read_bytes()]==['DAIMOS.MK']; print('PASS: only DAIMOS.MK changed among %d staged files' % len(a))
PY
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes-v1.sh" "$work/probes" 43200
python3 "$repo/tests/validation/daimos-native-kcc-assembly-probes-v1.py" "$work/native-v1.mk" "$work/probes"
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits-v1.py" "$DAIMOS_REPO" "$work/probes"
# Guest still uses the frozen 36-character DSH, not the current 64-char source.
python3 - "$work/probes" <<'PY'
from pathlib import Path
import re,sys
for l in Path(sys.argv[1]).read_text().splitlines():
    if l.startswith('command '):
        assert all(len(t)<=36 for t in re.findall(r'[^ ;&!<>()]+',l[8:])),l
PY
export KCC_DOBJ_REF_V1=$work/reference-v1
DCS_PORT=${DCS_PORT:-33203} GE_PORT=${GE_PORT:-47203} python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$KCC_ORIGINAL_BUILD" "$work/fixtures" "$work" "$KCC_RESUME_RUNTIME" "$work/candidate-v1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
