#!/usr/bin/env python3
"""Validate package-reader migration on actual linked images and mutations."""
import os,pathlib,struct,sys,tempfile
P=pathlib.Path
sys.path.insert(0,str(P(__file__).resolve().parents[1]/'lib'))
from mres_package_v124 import read_mres
matrix=P(sys.argv[1]);build=P(sys.argv[2]);w=P(tempfile.mkdtemp(prefix='mres-diagnostics-v126.',dir=os.environ.get('TMPDIR') or str(P.home()/'tmp')))
print('MRES diagnostic reader evidence:',w)
n=0
for p in matrix.glob('*.pkg'):
    if '-paired' in p.name:continue
    image,bss,relocs,exports=read_mres(p)
    assert image and len(relocs)==(len(image)+17)//18 and exports==(0,);n+=1
assert n==126,n
for name in ('tape','memfs','d6fs'):
    p=build/(name+'-mres.dobj');image,bss,relocs,exports=read_mres(p)
    assert image and bss>=0 and exports and any((v & 0o525252525252) for v in relocs)
    raw=p.read_bytes();words=list(struct.unpack('<'+'Q'*(len(raw)//8),raw))
    for i,value in ((0,0),(1,0),(5,0),(6,0),(7,0),(8,0o777777777777)):
        bad=words.copy();bad[i]=value;f=w/(name+'-%d.dobj'%i);f.write_bytes(struct.pack('<'+'Q'*len(bad),*bad))
        try:read_mres(f)
        except ValueError:pass
        else:raise AssertionError('unsafe package accepted: '+str(f))
print('PASS 126 matrix packages, 3 actual boot packages, 18 malformed package mutations')
