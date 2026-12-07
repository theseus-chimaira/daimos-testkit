"""Reproduce the V18 descriptor table from the frozen policy oracle."""
from pathlib import Path
import sys

oracle=Path(__file__).parent/"oracle-v17.tsv"
d={n:int(v,8) for n,v in (line.split() for line in oracle.read_text().splitlines())}
families=[(("", "I","M","B"),(0,1,2,3)),
          (("", "I","M","S"),(0,1,2,3)),
          (("", "L","E","LE","A","GE","N","G"),tuple(range(8))),
          (("", "E","A","N"),(0,2,4,6)),
          (("", "L","M","B"),(0,1,2,3))]
remaining=set(d);records={}
for typ,(suffix,offset) in enumerate(families):
    for n in sorted(d):
        v=d[n]
        group={n+k for k in suffix}
        if (v&3 and not (typ==3 and v&3==1)) or not group<=remaining:
            continue
        if not all(d.get(n+k)==v+i for k,i in zip(suffix,offset)):
            continue
        if typ==3:
            assert not v&512
            records[n]=1024|(v&~1)|((v&1)<<9)|3
        else:
            records[n]=1024|v|(typ&3)
        remaining-=group
for n in remaining:
    records[n]=d[n]

def key(n):
    k=0
    for ch in n:
        k=k*32+ord(ch)-64
    return k

expanded={}
for n,v in records.items():
    if v&1024:
        kind=v&3
        if kind==3:
            base=(v&508)|((v>>9)&1)
        else:
            base=v&1020
        if kind==0 and v&512 and not v&4:
            kind=4
        suffix,offset=families[kind]
    else:
        base=v;suffix=("",);offset=(0,)
    for suf,off in zip(suffix,offset):
        assert n+suf not in expanded
        expanded[n+suf]=base+off
assert expanded==d
short=sorted((key(n),n,v) for n,v in records.items() if len(n)<=5)
long=sorted((key(n),n,v) for n,v in records.items() if len(n)>5)
assert len(short)==151 and len(long)==6
for k,n,v in short:
    print("    DAS_W(0%012o), /* %s%s */"%((k<<11)|v,n,
        " family "+str(v&3) if v&1024 else ""))
for k,n,v in long:
    print("    if (m == DAS_W(0%012o)) return 0%04o; /* %s */"%(k,v,n))
if len(sys.argv)>1:
    src=Path(sys.argv[1]).read_text()
    for k,n,v in short:
        assert "DAS_W(0%012o), /* %s%s */"%((k<<11)|v,n,
            " family "+str(v&3) if v&1024 else "") in src
    for k,n,v in long:
        assert "if (m == DAS_W(0%012o)) return 0%04o; /* %s */"%(k,v,n) in src
