#!/bin/sh
# Preserve both native generations, resume with the exact installed G1
# compiler, and verify all final executable and assembly comparisons.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${KCC_GEN2_PREVIOUS_V1:?}" "${KCC_GEN2_CANDIDATE_V1:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_RESUME_BOOT_V1:?}" "${KCC_RESUME_DAS_V1:?}" "${KCC_RESUME_MKD6FS_V1:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1 KCC_RESUME_BOOT_V1 KCC_RESUME_DAS_V1 KCC_RESUME_MKD6FS_V1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
old=$KCC_GEN2_PREVIOUS_V1
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-gen2-resume-v1.XXXXXX")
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
mkdir -p "$work/fixtures/completed-v1" "$work/generation1-v1/completed-v1" "$work/candidate-v1/bootstrap-v1" "$work/reference-v1" "$work/decoded-v1"
ln -s "$KCC_GEN2_CANDIDATE_V1/staged-v1" "$work/candidate-v1/staged-v1"
cc -std=c99 -O2 -Wall -Wextra -I"$DAIMOS_REPO/tools/host" -o "$work/extract-path-v1" "$repo/tools/d6fs-extract-path-v1.c"
s6text --decode "$work/candidate-v1/staged-v1/DAIMOS.MK" "$work/native-v1.mk"
python3 - "$old" "$work" <<'PY'
import hashlib,re,struct,subprocess,sys
from pathlib import Path
old,work=map(Path,sys.argv[1:]); g1=work/'generation1-v1'; g2=work/'fixtures'; refs=work/'reference-v1'; boot=work/'candidate-v1/staged-v1/BOOT'
rows=[l.split('\t') for l in (old/'run/results.tsv').read_text().splitlines()]
assert rows[-1][:2]==['FAIL','native-generation2-v1'] and any(r[:2]==['PASS','native-resume-v1'] for r in rows)
s=(old/'run/simh.log').read_text(); first,second=s.split('MV BUILD BUILD-G1 AND MAKE NATIVE',1)
first=first.split('# MAKE NATIVE; ECHO STATUS:$?',1)[1]
assert 'KIR graph write failed in nodes at 211' in second
assert 'MAKE: RECIPE FAILED: BUILD/CCGEN2-GEN.S' in second
extract=lambda path,out: subprocess.run([str(work/'extract-path-v1'),str(old/'boot/disk'),path,str(out)],stderr=log,check=True)
def targets(text):
    return [l.split('MAKE: BUILD BUILD/',1)[1] for l in text.splitlines() if l.startswith('MAKE: BUILD BUILD/')]
n1=list(dict.fromkeys((old/'fixtures/completed-v1.list').read_text().splitlines()+targets(first)))
n2=list(dict.fromkeys(targets(second)[:-1]))
assert len(n1)==144 and len(n2)==93 and targets(second)[-1]=='CCGEN2-GEN.S'
assert set(n2)<=set(n1)
with (work/'extract-v1.log').open('w') as log:
    for tree,names,root in [('BUILD-G1',n1,g1),('BUILD',n2,g2)]:
        for n in names:
            extract('/OPTION/SOURCE/KCC/'+tree+'/'+n,root/'completed-v1'/n)
    for p in ('KCC','KCPP','KPARSE','KGEN','KOPT'):
        installed=work/'candidate-v1/bootstrap-v1'/(p+'.dxr')
        guest='/OPTION/BASE/EXEC/KCC' if p=='KCC' else '/OPTION/BASE/LIBEXEC/KCC/'+p
        extract(guest,installed)
        assert installed.read_bytes()==(g1/'completed-v1'/(p+'.DXR')).read_bytes(),p
        subprocess.run(['dxrcheck',str(installed)],check=True)
for n in n2: assert (g2/'completed-v1'/n).read_bytes()==(g1/'completed-v1'/n).read_bytes(),n
print('PASS: 144 G1 files, all 5 installed phases, 93 identical G2 files recovered',flush=True)
# Independently audit all generation-1 objects, archives and executable
# outputs (not just the identical subset) before continuing.
for n in n1:
    if n.endswith('.DOBJ'):
        packed=(g1/'completed-v1'/(n[:-5]+'.S')).read_bytes()
        source=work/'decoded-v1'/(n[:-5]+'.S')
        source.write_bytes(bytes((w>>shift)&127 for (w,) in struct.iter_unpack('<Q',packed) for shift in (29,22,15,8,1)).rstrip(b'\0'))
        subprocess.run(['das','-C','-O',str(refs/n),str(source)],check=True)
        assert (refs/n).read_bytes()==(g1/'completed-v1'/n).read_bytes(),n
rules={}
for l in (work/'native-v1.mk').read_text().replace('\\\n',' ').splitlines():
    m=re.match(r'^BUILD/([^:]+):\s*(.*)$',l)
    if m: rules[m[1]]=m[2].split()
for n in n1:
    if not n.endswith(('.DARC','.DXR')): continue
    deps=[str((refs if d.startswith('BUILD/') else boot)/d.split('/',1)[1]) for d in rules[n]]
    cmd=['darc','-o',str(refs/n)] if n.endswith('.DARC') else ['dlink','--daimos-uuo-relax','-b','020','-o',str(refs/n)]
    subprocess.run(cmd+deps,check=True)
    assert (refs/n).read_bytes()==(g1/'completed-v1'/n).read_bytes(),n
print('PASS: all G1 objects, archives and DXRs match independent host tools',flush=True)
for root,names in ((g1,n1),(g2,n2)):
    names.sort(key=lambda n:('.S','.DOBJ','.DARC','.DXR').index(Path(n).suffix))
    (root/'completed-v1.list').write_text('\n'.join(names)+'\n')
    (root/'completed-v1.sha256').write_text(''.join(hashlib.sha256((root/'completed-v1'/n).read_bytes()).hexdigest()+'  '+str(root/'completed-v1'/n)+'\n' for n in names))
(g2/'link-build-v3').symlink_to((old/'fixtures/link-build-v3').resolve())
with (work/'probes').open('w') as f:
    def probe(n,cmd,extra='',timeout=600):
        f.write(f'probe {n}\ncommand {cmd}; ECHO STATUS:$?\nline ^STATUS:0$\n{extra}timeout {timeout}\nend\n')
    probe('cwd-v1','CD /OPTION/SOURCE/KCC')
    for p in ('KCC','KCPP','KPARSE','KGEN','KOPT'):
        # Use the known short absolute names without exceeding DSH 36.
        guest='/OPTION/BASE/EXEC/KCC' if p=='KCC' else '/OPTION/BASE/LIBEXEC/KCC/'+p
        probe('installed-'+p,'CMP BUILD-G1/'+p+'.DXR '+guest)
    probe('resume-dir-create-v1','TOUCH BUILD/RESUME.V1')
    probe('resume-dir-remove-v1','RM BUILD/RESUME.V1')
    probe('resume-dir-stat-v1','STAT BUILD','not_contains MTIME 000000000000\n')
    for n in n2: probe('touch-'+n,'TOUCH BUILD/'+n)
    forbidden=''.join('not_line ^MAKE: BUILD BUILD/'+n.replace('.',r'\.')+'$\n' for n in n2)
    cmd='MAKE NATIVE NATIVE_KCC=/OPTION/BASE/EXEC/KCC'
    probe('gen2-dry-v1','MAKE -N NATIVE NATIVE_KCC=/OPTION/BASE/EXEC/KCC',forbidden+'contains MAKE: BUILD BUILD/CCGEN2-GEN.S\n',3600)
    probe('gen2-resume-v1',cmd,'not_contains RECIPE FAILED\nnot_contains Internal error\n',43200)
    start=(old/'probes').read_text().index('probe native-generation2-compare-KCC-v1\n')
    f.write((old/'probes').read_text()[start:])
# All probes still have to fit the frozen shell, not the new 64-char DSH.
for l in (work/'probes').read_text().splitlines():
    if l.startswith('command '): assert len(l[8:])<=180 and all(len(t)<=36 for t in re.findall(r'[^ ;&!<>()]+',l[8:])),l
PY
export KCC_RESUME_G1_V1=$work/generation1-v1
DCS_PORT=${DCS_PORT:-33211} GE_PORT=${GE_PORT:-47211} python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$KCC_ORIGINAL_BUILD" "$work/fixtures" "$work" "$KCC_RESUME_RUNTIME" "$work/candidate-v1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
