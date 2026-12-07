"""Validate literal I/O counts and independent reference image."""
from pathlib import Path
import collections
import re
import struct
import sys
w=Path(sys.argv[1])
def rd(p):
    return [v for v, in struct.iter_unpack("<Q",p.read_bytes())]
f=w/"fixtures-v2"
a=rd(f/"LITIDX.DXR"); b=rd(f/"image-v1.binwords")
n=a[1]>>18
assert n==len(b) and a[2:2+n]==b
r=[0]*((n+35)//36)
for i in range(67):
    r[i//36]|=1<<(35-i%36)
assert a[2+n:]==r
print("version\tmode\tseeks\treads\twords\tuser_insn\tpeak\tstack")
for ver in ("v14","v15"):
    p=w/f"lit-{ver}"/"guest-v1/run"
    rows=(p/"results.tsv").read_text().splitlines()
    assert len(rows)==4 and all(x.startswith("PASS\t") for x in rows)
    c=collections.Counter(); words=0; exits=0
    for line in (p/"simh.log").read_text().splitlines():
        m=re.search(r"DASLITIO slot=(\d+) op=(\d+) pos=(\d+) arg=(\d+) whence=(\d+) ret=([0-7]+)",line)
        if m:
            op=int(m[2]); arg=int(m[4]); ret=int(m[6],8)
            c[op]+=1
            if op==3:
                assert ret<=arg
                words+=ret
        m=re.search(r"DASOBS V1 slot=(\d+) vm=(\d+) own_peak=(\d+) sp_initial=(\d+) sp_max=(\d+) insn=(\d+) bad=(\d+)",line)
        if m:
            slot,vm,peak,initial,sp,insn,bad=map(int,m.groups())
            assert vm==15360 and peak==15688 and not bad
            assert c[1]==c[4]==1 and c[2]>0 and c[3]>0
            assert c[2]-c[3]==28 # one append seek per distinct literal
            print(ver,("DXR","DOBJ")[exits],c[2],c[3],words,insn,peak,sp-vm+1025,sep="\t")
            c.clear(); words=0; exits+=1
    assert exits==2 and not c
