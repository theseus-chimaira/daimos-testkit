"""DOBJ research reader extracted unchanged from V292 census."""
from pathlib import Path
import struct
HALF=(1<<18)-1

def read_obj(path):
    raw=Path(path).read_bytes(); a=struct.unpack('<%dQ'%(len(raw)//8),raw)
    t,d=a[1]>>18,a[1]&HALF; ns,nr=a[2]&HALF,a[3]>>18
    pos=5+t+d; entries=set(); syms=[]; relocs=[]
    for i in range(ns):
        h,v=a[pos:pos+2]; pos+=2; length=(h>>18)&63
        chars=[]
        for n in a[pos:pos+(length+3)//4]:
            chars.extend((n>>27&127,n>>18&127,n>>9&127,n&127))
        name=bytes(chars[:length]).decode('ascii'); pos+=(length+3)//4
        kind,sec=(h>>33)&7,(h>>30)&7
        syms.append((name,kind,sec,v))
        if kind==1 and sec==1:entries.add(v&HALF)
    for i in range(nr):
        h,s,add=a[pos:pos+3];pos+=3
        relocs.append(((h>>33)&7,(h>>30)&7,(h>>27)&7,h&HALF,s&HALF,add))
    assert pos==len(a)
    reloc_sites={r[3] for r in relocs if r[0]==1}
    for loc,typ,target,off,s,add in relocs:
        if typ in (1,3) and target==1:entries.add(add&HALF)
    return raw,list(a[5:5+t]),entries,reloc_sites,syms,relocs
