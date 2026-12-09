#!/usr/bin/env python3
"""Check real MRES-only halfword fixups; DXR rejection remains strict.
Arguments: source-built candidate DLINK, old paired-output DLINK, boot build log.
The old tool is used only as a byte oracle for valid MRES, never for booting
or executing its invalid base-zero DXR companion.
"""
import os, pathlib, shlex, struct, subprocess as sp, sys, tempfile
P=pathlib.Path
new,old,log=map(lambda p:P(p).resolve(),sys.argv[1:4])
w=P(tempfile.mkdtemp(prefix='dlink-mres-only-test-v123.',dir=os.environ.get('TMPDIR') or str(P.home()/'tmp')))
print('MRES-only evidence:',w,flush=True)
lines=log.read_text().splitlines(); count=0
for name in ('tape','memfs','d6fs'):
    start=next(i for i,l in enumerate(lines) if l.startswith(str(new)+' ') and ' -M ' in l and '/'+name+'-mres.map' in l)
    cmd=lines[start];i=start
    while cmd.endswith('\\'):
        i+=1;cmd=cmd[:-1]+lines[i]
    args=shlex.split(cmd)[1:]; orig=P(args[args.index('-R')+1]);origmap=P(args[args.index('-M')+1])
    obj=w/(name+'.dobj');mp=w/(name+'.map');args[args.index('-R')+1]=str(obj);args[args.index('-M')+1]=str(mp)
    sp.run([new,*args],check=True)
    assert obj.read_bytes()==orig.read_bytes() and mp.read_bytes()==origmap.read_bytes()
    b=obj.read_bytes();words=struct.unpack('<'+'Q'*(len(b)//8),b);iw,bw=words[6]>>18,words[6]&0o777777;rw,ne=words[7]>>18,words[7]&0o777777
    startmap=8+(ne+1)//2+iw;codes=[(words[startmap+i//18]>>(34-2*(i%18)))&3 for i in range(iw)]
    # The actual packer may put code 0 in any unused map bits.
    assert any(c&2 for c in codes),name
    oldobj=w/(name+'-old.dobj');oldmap=w/(name+'-old.map');oldargs=args.copy();oldargs[oldargs.index('-R')+1]=str(oldobj);oldargs[oldargs.index('-M')+1]=str(oldmap)
    sp.run([old,'-o',w/(name+'-invalid-reference.dxr'),*oldargs],check=True)
    assert oldobj.read_bytes()==obj.read_bytes() and oldmap.read_bytes()==mp.read_bytes()
    badargs=args.copy();badobj=w/(name+'-rejected.dobj');badmap=w/(name+'-rejected.map');badargs[badargs.index('-R')+1]=str(badobj);badargs[badargs.index('-M')+1]=str(badmap)
    bad=w/(name+'-rejected.dxr');r=sp.run([new,'-o',bad,*badargs],capture_output=True,text=True)
    assert r.returncode and 'LH18' in r.stderr and not any(p.exists() for p in (bad,badobj,badmap))
    print(name,iw,'words',sum(bool(c&2) for c in codes),'LH18 fixes; exact MRES and map; paired DXR rejected',flush=True);count+=1
    # MRES-only is not allowed to ignore requested DXR semantics.
    for flag in ('--pure','--xip','--rt-required','--compressible-mutable'):
        r=sp.run([new,flag,*badargs],capture_output=True)
        assert r.returncode and not badobj.exists() and not badmap.exists();count+=1
print('PASS:',count,'package/option cases')
