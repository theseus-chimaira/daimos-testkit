#!/usr/bin/env python3
"""MRES-only output versus independent DOBJ image/halfword oracle.
Replay the exact previously qualified v337 DXR cells without changing the
installed linker. Native execution outcomes carry over only for identical DXRs.
"""
import hashlib,json,os,pathlib,runpy,subprocess as sp,sys,tempfile
P=pathlib.Path
root=P.home()/'git/pdp10-testkit/tools'
sys.path.insert(0,str(root))
O=runpy.run_path(str(root/'audit-pdp6-gcc-price-forms-v7.py'))
H=(1<<18)-1
sha=lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
new=P(sys.argv[1]).resolve()
old=P.home()/'tmp/gcc-phase-g-reloc-v337.hFO4akFN'
report=old/'g3-candidate.json'
assert sha(report)=='b33bd5e8548e7e65e959118be7e7aacbd2a80f5e251a859b3ab0a8bc67dad41b'
r=json.loads(report.read_text());f=old/'g3-candidate/fixtures'
w=P(tempfile.mkdtemp(prefix='dlink-mres-matrix-v124.',dir=os.environ.get('TMPDIR') or str(P.home()/'tmp')))
print('MRES matrix evidence:',w,flush=True)
for row in r['fixture_objects']:
    assert sha(f/(row['fixture']+'.dobj'))==row['object_sha256']

def paths(case):
    p=[f/(case+'.dobj')]
    if '-symbol-' in case:p.append(f/(case+'.darc'))
    return p

def run(args,accept):
    q=sp.run([new,*map(str,args)],capture_output=True,text=True)
    assert (q.returncode==0)==accept,(args,q.stderr)
    return q.stderr

rows=[]
for row in r['links']:
    name,b,accept=(row[k] for k in ('case','base','accepted'))
    dst=w/('%s-%o.dxr'%(name,b))
    err=run(['-b','%o'%b,'-o',dst,*paths(name)],accept)
    if accept:assert sha(dst)==row['image_sha256']==row['oracle_sha256']
    else:assert not dst.exists() and 'LH18' in err
    rows.append(dict(case=name,base=b,accept=accept))
print('PASS 378 DXR cells (72 rejects)',flush=True)
cases=sorted({x['case'] for x in rows});counts=[0]*4
for name in cases:
    p=paths(name);a={'provider':O['archive'](p[1])} if len(p)==2 else {}
    objects,selected,defs=O['resolve']([O['object_data'](O['words'](p[0]))],a)
    tw,dw,bw,addresses,image=O['replay_image'](objects,defs,0)
    codes=[0]*len(image);t,d=0,tw
    for obj in objects:
        for sec,kind,target,off,sym,add in obj['relocs']:
            if kind in (1,3) or defs[obj['symbols'][sym-1][0]][1]!=0:
                codes[(t if sec==1 else d)+off]|=2 if kind in (3,4) else 1
        t+=len(obj['text']);d+=len(obj['data'])
    bitmap=[0]*((len(image)+17)//18)
    for i,c in enumerate(codes):bitmap[i//18]|=c<<(34-2*(i%18));counts[c]+=1
    pkg=w/(name+'.pkg');mp=w/(name+'.map');args=['-R',pkg,'-N','package','-X','start','-M',mp,*p]
    run(args,True)
    actual=O['object_data'](O['words'](pkg))
    expected=[O['sixbit']('MRES1 '),len(image)<<18|bw,len(bitmap)<<18|1,addresses['start']<<18,*image,*bitmap]
    assert list(actual['data'])==expected and not actual['text'] and not actual['bss'] and not actual['relocs'],name
    assert actual['symbols']==[('package',1,2,0)],actual['symbols']
    assert actual['integer_abi']==objects[0]['integer_abi']
    # The unchanged two-output contract permits only representable DXRs.
    paired=w/(name+'-paired.dxr');other=w/(name+'-paired.pkg');othermap=w/(name+'-paired.map')
    accept=not any(c&2 for c in codes)
    run(['-o',paired,'-R',other,'-N','package','-X','start','-M',othermap,*p],accept)
    if accept:assert pkg.read_bytes()==other.read_bytes() and mp.read_bytes()==othermap.read_bytes()
    else:assert not any(x.exists() for x in (paired,other,othermap))
assert len(cases)==126 and counts[1] and counts[2] and counts[3]
print('PASS 126 independent MRES-only / 126 paired cases; map codes',counts,flush=True)
# Failure cleanup and option checks for the new mode.
p=paths(cases[0]);out=w/'bad.pkg';mp=w/'bad.map'
for flags in (['-b','20'],['--pure'],['--xip'],['--rt-required'],['--compressible-mutable'],['--strip-unused'],['--extended','0','0','0'],['-X','unknown']):
    run([*flags,'-R',out,'-N','package','-M',mp,*p],False)
    assert not out.exists() and not mp.exists()
run(['-R',out,'-N','package','-M',w/'missing'/'map',*p],False)
assert not out.exists()
print('PASS 9 failure and cleanup cases',flush=True)
(w/'result.json').write_text(json.dumps(dict(candidate_sha256=sha(new),prior_sha256=sha(report),dxr=378,mres_only=len(cases),paired=len(cases),map_codes=counts,negative=9),indent=2)+'\n')
