#!/bin/sh
# Recover completed generation-1 files after FCB exhaustion. Reserve space
# for generation 2 in a newly formatted private image; never alter old media.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_FCB_PREVIOUS_V1:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_RESUME_BOOT_V1:?}" "${KCC_RESUME_DAS_V1:?}" "${KCC_RESUME_MKD6FS_V1:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1 KCC_RESUME_BOOT_V1 KCC_RESUME_DAS_V1 KCC_RESUME_MKD6FS_V1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
old=$KCC_FCB_PREVIOUS_V1
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-fcb-resume-v1.XXXXXX")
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
mkdir -p "$work/fixtures/completed-v1" "$work/reference-v1" "$work/decoded-v1"
cc -std=c99 -O2 -Wall -Wextra -I"$DAIMOS_REPO/tools/host" -o "$work/extract-path-v1" "$repo/tools/d6fs-extract-path-v1.c"
python3 - "$old" "$work" <<'PY'
import hashlib,re,struct,subprocess,sys
from pathlib import Path
old,work=map(Path,sys.argv[1:]); fixtures=work/'fixtures'; dst=fixtures/'completed-v1'; refs=work/'reference-v1'; boot=old/'candidate-v1/staged-v1/BOOT'
rows=[l.split('\t') for l in (old/'run/results.tsv').read_text().splitlines()]
assert sum(r[0]=='PASS' for r in rows)==68 and rows[-1][:2]==['FAIL','native-resume-v1']
s=(old/'run/simh.log').read_text().split('# MAKE NATIVE; ECHO STATUS:$?',1)[1]
assert 'D27364\nMAKE: RECIPE FAILED: BUILD/BOOT-BACKEND-V64V.DOBJ' in s
actual=[l.split('MAKE: BUILD BUILD/',1)[1] for l in s.splitlines() if l.startswith('MAKE: BUILD BUILD/')]
assert actual[-1]=='BOOT-BACKEND-V64V.DOBJ'
names=list(dict.fromkeys((old/'fixtures/completed-v1.list').read_text().splitlines()+actual[:-1]))
assert len(names)==126
with (work/'extract-v1.log').open('w') as log:
    for n in names:
        subprocess.run([str(work/'extract-path-v1'),str(old/'boot/disk'),'/OPTION/SOURCE/KCC/BUILD/'+n,str(dst/n)],stderr=log,check=True)
        ref=old/'fixtures/completed-v1'/n
        if ref.is_file(): assert (dst/n).read_bytes()==ref.read_bytes(),n
print('PASS: 126 completed native files extracted',flush=True)
for n in names:
    if n.endswith('.S'):
        source=bytes((w>>shift)&127 for (w,) in struct.iter_unpack('<Q',(dst/n).read_bytes()) for shift in (29,22,15,8,1)).rstrip(b'\0')
        (work/'decoded-v1'/n).write_bytes(source)
    if n.endswith('.DOBJ'):
        # Every saved assembly/object pair must agree with the independent
        # unoptimized host assembler, not just with the previous disk.
        src=n[:-5]+'.S'; source=work/'decoded-v1'/src
        if not source.exists():
            source.write_bytes(bytes((w>>shift)&127 for (w,) in struct.iter_unpack('<Q',(dst/src).read_bytes()) for shift in (29,22,15,8,1)).rstrip(b'\0'))
        subprocess.run(['das','-C','-O',str(refs/n),str(source)],check=True)
        assert (refs/n).read_bytes()==(dst/n).read_bytes(),n
print('PASS: 53 native objects match independent host DAS',flush=True)
rules={}
mk=(old/'native-v1.mk').read_text()
for l in mk.replace('\\\n',' ').splitlines():
    m=re.match(r'^BUILD/([^:]+):\s*(.*)$',l)
    if m: rules[m[1]]=m[2].split()
for n in names:
    if not n.endswith(('.DARC','.DXR')): continue
    deps=[str((refs if d.startswith('BUILD/') else boot)/d.split('/',1)[1]) for d in rules[n]]
    cmd=['darc','-o',str(refs/n)] if n.endswith('.DARC') else ['dlink','--daimos-uuo-relax','-b','020','-o',str(refs/n)]
    subprocess.run(cmd+deps,check=True)
    assert (refs/n).read_bytes()==(dst/n).read_bytes(),n
    if n.endswith('.DXR'): subprocess.run(['dxrcheck',str(dst/n)],check=True)
print('PASS: 16 archives and 3 native DXRs match independent host tools',flush=True)
names=sorted(names,key=lambda n:('.S','.DOBJ','.DARC','.DXR').index(Path(n).suffix))
(fixtures/'completed-v1.list').write_text('\n'.join(names)+'\n')
(fixtures/'completed-v1.sha256').write_text(''.join(hashlib.sha256((dst/n).read_bytes()).hexdigest()+'  '+str(dst/n)+'\n' for n in names))
(fixtures/'link-build-v3').symlink_to((old/'fixtures/link-build-v3').resolve())
# Native old MAKE can re-stat normal directory prerequisites. Preserve the
# frozen build; reject any recompile on the dry-run. During actual MAKE,
# shared prerequisites can be revisited when BUILD directory mtime changes.
with (work/'probes').open('w') as f:
    def probe(n,cmd,extra='',timeout=600):
        f.write(f'probe {n}\ncommand {cmd}; ECHO STATUS:$?\nline ^STATUS:0$\n{extra}timeout {timeout}\nend\n')
    probe('cwd-v1','CD /OPTION/SOURCE/KCC')
    probe('resume-dir-create-v1','TOUCH BUILD/RESUME.V1')
    probe('resume-dir-remove-v1','RM BUILD/RESUME.V1')
    probe('resume-dir-stat-v1','STAT BUILD','not_contains MTIME 000000000000\n')
    for n in names: probe('touch-'+n,'TOUCH BUILD/'+n)
    forbidden=''.join('not_line ^MAKE: BUILD BUILD/'+n.replace('.',r'\.')+'$\n' for n in names)
    probe('native-dry-v1','MAKE -N NATIVE',forbidden+'contains MAKE: BUILD BUILD/BOOT-BACKEND-V64V.DOBJ\n',3600)
    probe('native-resume-v1','MAKE NATIVE','not_contains RECIPE FAILED\nnot_contains Internal error\n',43200)
PY
sh "$repo/tests/validation/daimos-native-kcc-generation2-probes-v1.sh" "$work/probes" 43200
python3 "$repo/tests/validation/daimos-native-kcc-assembly-probes-v1.py" "$old/native-v1.mk" "$work/probes"
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits-v1.py" "$DAIMOS_REPO" "$work/probes"
# Do not seed reference files into the guest: independent host comparisons
# above are sufficient for retained files and save on-disk FCB slots.
DCS_PORT=${DCS_PORT:-33207} GE_PORT=${GE_PORT:-47207} python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$KCC_ORIGINAL_BUILD" "$work/fixtures" "$work" "$KCC_RESUME_RUNTIME" "$old/candidate-v1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
