#!/usr/bin/env python3
"""Replay reviewed historical R023 and link new native alternatives."""
import csv
import hashlib
import pathlib
import struct
import subprocess
import sys
import os

research, out, opt, link = map(pathlib.Path, sys.argv[1:])
v101 = research / 'p10super-p10fold-20261211-v101'
v92 = research / 'p10super-p10fold-20261211-v92/data'
v93 = research / 'p10super-p10fold-20261211-v93/data'
v90 = research / 'p10super-p10fold-20261211-v90/data'
v100 = research / 'p10super-p10fold-20261211-v100/data'
prefix = pathlib.Path(os.environ['PDP10_PREFIX']) / 'bin'
generator = v101 / 'source-alternatives-v101.py'
out.mkdir()


def read(path):
    with path.open(newline='') as f:
        return list(csv.DictReader(f, delimiter='\t'))


def write(path, fields, rows):
    with path.open('w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=fields, delimiter='\t',
                           lineterminator='\n')
        w.writeheader()
        w.writerows(rows)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def generate(review, destination, *flags, ok=True):
    p = subprocess.run([sys.executable, generator, v92/'rules-v92.tsv',
                        v92/'bindings-v92.tsv', review, destination, *flags],
                       capture_output=True, text=True)
    if ok:
        p.check_returncode()
        return read(destination/'alternatives.tsv')
    if p.returncode == 0:
        raise AssertionError('unexpected emission from invalid review')
    return p.stderr


native = read(v101/'data/reviews-v101.tsv')
fields = list(native[0])
sources = {r['object']: r['source'] for r in read(v92/'bindings-v92.tsv')}
hashes = {r['path']: r['sha256'] for r in read(v100/'inputs-v100.tsv')}
# Retain the exact previous reviews, including the two related V92
# job-control edits. They are replay inputs, not general rewrite rules.
reasons = {
    178: 'V93 L61: AC6 dead after converging TDZA paths.',
    167: 'V93 L47: AC6 overwritten or call on loop reentry.',
    3732: 'V93 L1554: AC6 not consumed at continuation.',
    4080: 'V92 L1735: AC7 overwritten by second MOVEI.',
    4084: 'V92 L1735: AC7 overwritten by JSP7 frame entry.',
    4104: 'V93 L1738: AC6 volatile, not argument to tail call.',
    4505: 'V93 L1876: AC6 not live at pf62_child call.'
}
historic = []
for r in read(v92/'rules-v92.tsv'):
    if r['rule'] != 'R023' or r['domain'] != 'dsh-v73':
        continue
    obj = r['object']
    historic.append(dict(domain=r['domain'], object=obj, offset=r['offset'],
                         object_sha256=hashes[obj],
                         source_sha256=hashes[sources[obj]],
                         review=reasons[int(r['offset'])]))
assert len(historic) == 7
review = out/'historic.tsv'
write(review, fields, historic)
replay = generate(review, out/'historic')
expected = [pathlib.Path(x) for x in
            (v93/'selected/objects.list').read_text().splitlines()]
assert len(replay) == 3 and sum(int(r['sites']) for r in replay) == 7
for r in replay:
    obj = pathlib.Path(r['object'])
    # Identify the prior output by its original source slot, not its name.
    if obj.name == 'exec-immediate-v91.dobj':
        ref = next(x for x in expected if x.name == 'candidate-7-v93.dobj')
    else:
        ref = next(x for x in expected if x.parent.name == obj.stem)
    assert pathlib.Path(r['candidate']).read_bytes() == ref.read_bytes(), obj
print('DSH: 7 reviewed sites, 3 exact prior candidate objects PASS', flush=True)

# A source candidate without explicit review remains a report only.
empty = out/'empty.tsv'
write(empty, fields, [])
assert generate(empty, out/'empty') == []
stale = dict(native[0], object_sha256='0'*64)
write(out/'stale.tsv', fields, [stale])
assert 'review input changed' in generate(out/'stale.tsv', out/'stale', ok=False)
unknown = dict(native[0], offset='0')
write(out/'unknown.tsv', fields, [unknown])
assert 'no matching reviewed' in generate(out/'unknown.tsv', out/'unknown', ok=False)
print('Empty, stale and unknown review regressions 3/3 PASS', flush=True)

rows = generate(v101/'data/reviews-v101.tsv', out/'native', '--all-masks')
prior = {r['domain']: r for r in read(v90/'best-v90.tsv')}
results = []
for row in rows:
    domain = row['domain']
    obj, candidate = map(pathlib.Path, (row['object'], row['candidate']))
    base = v90/'selected'/domain
    paths = (base/'objects.list').read_text().splitlines()
    assert paths.count(str(obj)) == 1
    d = out/domain
    d.mkdir()
    manifest = d/'alternatives.tsv'
    manifest.write_text(''.join(x + ('\t'+str(candidate) if x == str(obj) else '') + '\n'
                                for x in paths))
    with (d/'scores.tsv').open('w') as f:
        subprocess.run([opt,'score','-L',d/'best.list','-P',d/'best.fold',manifest],
                       check=True, stdout=f)
    scores = read(d/'scores.tsv')
    assert len(scores) == 2
    for name, ps in [('reference', paths),
                     ('candidate', [str(candidate) if x == str(obj) else x for x in paths])]:
        v = d/name
        v.mkdir()
        (v/'objects.list').write_text(''.join(x+'\n' for x in ps))
        plan = v/'exact.fold'
        with (v/'fold.log').open('wb') as f:
            subprocess.run([opt,'fold','--exact','-m','1','-P',plan,*ps],
                           check=True,stdout=f,stderr=subprocess.STDOUT)
        dxr, mp = v/'image.dxr', v/'image.map'
        subprocess.run([link,'--daimos-uuo-relax','-b','020','--fold-plan',plan,
                        '-o',dxr,'-M',mp,*ps],check=True,capture_output=True)
        subprocess.run([prefix/'dxrcheck',dxr],check=True,capture_output=True)
        h = struct.unpack_from('<Q',dxr.read_bytes(),8)[0]
        image, bss = h>>18, h&0o777777
        fold = sum(int(l.split('\t')[-1],8) for l in plan.read_text().splitlines()[1:])
        assert bss == int(prior[domain]['bss'])
        if name == 'reference':
            assert image == int(prior[domain]['image'])
            assert sha(dxr) == prior[domain]['sha256']
            assert mp.read_bytes() == (base/'image.map').read_bytes()
        results.append(dict(domain=domain,variant=name,image=image,bss=bss,
                            fold_words=fold,sha256=sha(dxr)))
        print(domain,name,image,bss,fold,flush=True)
    assert int(scores[0]['resident_before']) - int(scores[1]['resident_before']) == 1
    chosen = str(candidate) in (d/'best.list').read_text().splitlines()
    ref, cand = results[-2:]
    assert (cand['image'] < ref['image']) == chosen
    assert ref['image'] - cand['image'] == (int(scores[0]['resident_after']) -
                                           int(scores[1]['resident_after']))
write(out/'links.tsv',list(results[0]),results)
print('Native exact baseline hashes 3/3, DXRCHECK 6/6 PASS',flush=True)
