#!/usr/bin/env python3
"""Replay V101 and V94 selected sites; score and link V102 MAKE choices."""
import csv
import hashlib
import pathlib
import struct
import subprocess
import sys
import os

research, out, opt, link = map(pathlib.Path, sys.argv[1:])
v102 = research/'p10super-p10fold-20261211-v102'
v101 = research/'p10super-p10fold-20261211-v101/data'
v92 = research/'p10super-p10fold-20261211-v92/data'
v93 = research/'p10super-p10fold-20261211-v93/data'
v94 = research/'p10super-p10fold-20261211-v94/data'
v90 = research/'p10super-p10fold-20261211-v90/data'
prefix = pathlib.Path(os.environ['PDP10_PREFIX'])/'bin'
out.mkdir()


def read(path):
    with path.open(newline='') as f:
        return list(csv.DictReader(f, delimiter='\t'))


def write(path, fields, rows):
    with path.open('w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=fields, delimiter='\t',
                                lineterminator='\n')
        writer.writeheader()
        writer.writerows(rows)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def generate(review, destination, *flags, ok=True):
    p = subprocess.run([sys.executable, v102/'source-alternatives-v102.py',
                        v92/'rules-v92.tsv', v92/'bindings-v92.tsv',
                        review, destination, *flags], capture_output=True,
                       text=True)
    if ok:
        p.check_returncode()
        return read(destination/'alternatives.tsv')
    if p.returncode == 0:
        raise AssertionError('unexpected success for invalid review')
    return p.stderr


reviews = read(v102/'data/reviews-v102.tsv')
fields = list(reviews[0])
hist = [dict(r, rule='R023') for r in read(v101/'historic-reviews-v101.tsv')]
# Combine the seven R023 sites and one existing R025 script-copy site.
hist += [r for r in reviews if r['domain']=='dsh-v73']
write(out/'historic.tsv', fields, hist)
replay = generate(out/'historic.tsv', out/'historic')
expected = [pathlib.Path(x) for x in
            (v93/'selected/objects.list').read_text().splitlines()]
v94_slot = next(line.split('\t') for line in
                (v94/'selected/alternatives.tsv').read_text().splitlines()
                if '\t' in line)
# V94 mask 2 is script-copy only (mask 1 is the stack-address pair).
assert len(replay) == 3 and sum(int(r['sites']) for r in replay)==8
for r in replay:
    obj = pathlib.Path(r['object'])
    if obj.name=='exec-immediate-v91.dobj':
        ref = pathlib.Path(v94_slot[2])
    else:
        ref = next(x for x in expected if x.parent.name==obj.stem)
    assert pathlib.Path(r['candidate']).read_bytes()==ref.read_bytes(), obj
print('DSH mixed R023/R025: 8 sites, 3 historical DOBJ byte-identical PASS', flush=True)

# Also preserve V101 native R023 results byte-for-byte.
replay = generate(v101/'reviews-v101.tsv', out/'r023', '--all-masks')
old = {r['domain']: r['candidate'] for r in read(v101/'alternatives-v101.tsv')}
assert len(replay)==3
for r in replay:
    assert pathlib.Path(r['candidate']).read_bytes()==pathlib.Path(old[r['domain']]).read_bytes()
print('V101 native R023 replay 3/3 PASS',flush=True)

native = [r for r in reviews if r['domain']!='dsh-v73']
write(out/'native.tsv',fields,native)
write(out/'empty.tsv',fields,[])
assert generate(out/'empty.tsv',out/'empty')==[]
write(out/'stale.tsv',fields,[dict(native[0],source_sha256='0'*64)])
assert 'review input changed' in generate(out/'stale.tsv',out/'stale',ok=False)
write(out/'wrong-rule.tsv',fields,[dict(native[0],rule='R023')])
assert 'no matching reviewed' in generate(out/'wrong-rule.tsv',out/'wrong-rule',ok=False)
print('Empty, stale and wrong-rule review regressions 3/3 PASS',flush=True)

rows = generate(out/'native.tsv',out/'native','--all-masks')
prior = {r['domain']: r for r in read(v90/'best-v90.tsv')}
results = []
for r in rows:
    domain = r['domain']
    obj, candidate = map(pathlib.Path,(r['object'],r['candidate']))
    base = v90/'selected'/domain
    paths = (base/'objects.list').read_text().splitlines()
    assert paths.count(str(obj))==1
    d = out/domain
    d.mkdir()
    manifest = d/'alternatives.tsv'
    manifest.write_text(''.join(x+('\t'+str(candidate) if x==str(obj) else '')+'\n'
                                for x in paths))
    with (d/'scores.tsv').open('w') as f:
        subprocess.run([opt,'score','-L',d/'best.list','-P',d/'best.fold',manifest],
                       check=True,stdout=f)
    scores = read(d/'scores.tsv')
    assert len(scores)==2
    for name, ps in [('reference', paths),
                     ('candidate',[str(candidate) if x==str(obj) else x for x in paths])]:
        v = d/name
        v.mkdir()
        (v/'objects.list').write_text(''.join(x+'\n' for x in ps))
        plan = v/'exact.fold'
        with (v/'fold.log').open('wb') as f:
            subprocess.run([opt,'fold','--exact','-m','1','-P',plan,*ps],
                           check=True,stdout=f,stderr=subprocess.STDOUT)
        dxr, mp = v/'image.dxr',v/'image.map'
        subprocess.run([link,'--daimos-uuo-relax','-b','020','--fold-plan',plan,
                        '-o',dxr,'-M',mp,*ps],check=True,capture_output=True)
        subprocess.run([prefix/'dxrcheck',dxr],check=True,capture_output=True)
        h = struct.unpack_from('<Q',dxr.read_bytes(),8)[0]
        image,bss=h>>18,h&0o777777
        fold=sum(int(l.split('\t')[-1],8) for l in plan.read_text().splitlines()[1:])
        assert bss==int(prior[domain]['bss'])
        if name=='reference':
            assert image==int(prior[domain]['image'])
            assert sha(dxr)==prior[domain]['sha256']
            assert mp.read_bytes()==(base/'image.map').read_bytes()
        results.append(dict(domain=domain,variant=name,image=image,bss=bss,
                            fold_words=fold,sha256=sha(dxr)))
        print(domain,name,image,bss,fold,flush=True)
    assert int(scores[0]['resident_before'])-int(scores[1]['resident_before'])==1
    ref,cand=results[-2:]
    gain=ref['image']-cand['image']
    assert gain==int(scores[0]['resident_after'])-int(scores[1]['resident_after'])
    # The V80 scorer retains the first choice on a tie.
    assert (str(candidate) in (d/'best.list').read_text().splitlines())==(gain>0)
write(out/'links.tsv',list(results[0]),results)
print('MAKE reference hashes/maps 2/2; DXRCHECK 4/4 PASS',flush=True)
