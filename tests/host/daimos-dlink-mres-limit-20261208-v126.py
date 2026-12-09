#!/usr/bin/env python3
"""Exercise the complete MRES DOBJ DATA extent, including export words."""
import os,pathlib,struct,subprocess,sys,tempfile
P=pathlib.Path
sys.path.insert(0,str(P(__file__).resolve().parents[1]/'lib'))
from mres_package_v124 import HALF,read_mres,sixbit
link=P(sys.argv[1]).resolve();old=P(sys.argv[2]).resolve()
w=P(tempfile.mkdtemp(prefix='dlink-mres-limit-test-v126.',dir=os.environ.get('TMPDIR') or str(P.home()/'tmp')))
print('MRES extent evidence:',w,flush=True)
# An actual DAS root exports address zero. Additional DATA is a valid
# synthetic DOBJ1 with no symbols/relocations. The two inputs together
# represent a legal image but may exceed the package wrapper's DATA field.
source=w/'root.s';source.write_text('.text\n.global start\nstart: HALT\n')
root=w/'root.dobj';subprocess.run([P(os.environ['PDP10_PREFIX'])/'bin/das','-C','-O',root,source],check=True)
for ne in (0,1,32):
    n=(HALF-3-(ne+1)//2)*18//19
    assert n+(n+17)//18+3+(ne+1)//2<=HALF<(n+1)+(n+18)//18+3+(ne+1)//2
    for count in (n,n+1):
        data=w/('data-%d-%d.dobj'%(ne,count));data.write_bytes(struct.pack('<5Q',sixbit('DOBJ1 '),count-1,0,0,0)+bytes((count-1)*8))
        for mode in ('only','paired'):
            out=w/('%d-%d-%s.pkg'%(ne,count,mode));mp=out.with_suffix('.map');dxr=out.with_suffix('.dxr')
            args=['-R',out,'-N','package','-M',mp]+['-X','start']*ne+(['-o',dxr] if mode=='paired' else [])+[root,data]
            r=subprocess.run([link,*args],capture_output=True,text=True)
            if count==n:
                assert r.returncode==0,r.stderr
                image,bss,bitmap,exports=read_mres(out);assert len(image)==count and bss==0 and len(exports)==ne and not any(bitmap)
            else:
                assert r.returncode!=0 and 'MRES package exceeds DOBJ DATA extent' in r.stderr and not any(p.exists() for p in (out,mp,dxr))
# Confirm the former failure on the first overflow, not just a synthetic reject.
data=w/'data-0-248344.dobj';out=w/'old-overflow.pkg'
r=subprocess.run([old,'-R',out,'-N','package',root,data],capture_output=True);assert r.returncode==0
try:read_mres(out)
except ValueError:pass
else:raise AssertionError('old overflow did not corrupt package')
print('PASS 12 extent/mode cases and old malformed-output negative control')
