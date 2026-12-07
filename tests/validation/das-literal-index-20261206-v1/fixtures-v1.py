"""Generate exact literal text identity and pair extent fixtures."""
from pathlib import Path
import struct
import sys
w=Path(sys.argv[1])
# Includes same numeric value with different textual identity, different
# lengths, same-length nonmatches, one-word comma forms and pairs.
lits=["1","01","001","2","3","4","5","6","7",
      "10","11","12","13","14","15","16","17",
      "123","456","7654","12345","123456","1234567",
      "1,2","3,4","1,,2","MOVEI 2,7","MOVEI 2,6"]
# Repeated lookups, including early and late records.
source=".TEXT\n.ENTRY START\nSTART:\n"+"".join(
    "MOVE 1,["+x+"]\n" for x in lits+lits[::-1]+lits[::3]
)+"JRST START\n"
(w/"LITIDX.s").write_text(source,encoding="ascii")
b=source.encode("ascii")
b+=b"\0"*(-len(b)%5)
(w/"LITIDX.A").write_bytes(b"".join(struct.pack("<Q",
    sum(c<<(29-7*j) for j,c in enumerate(b[i:i+5])))
    for i in range(0,len(b),5)))
# Independent image oracle, all addresses are relative to TEXT origin.
values=[int(x,8) for x in lits[:23]] + [1,2,3,4,0o1000002,
    0o201100000007,0o201100000006]
offsets=[];pos=0
for x in lits:
    offsets.append(pos)
    pos+=2 if x in ("1,2","3,4") else 1
seq=lits+lits[::-1]+lits[::3]
assert len(values)==pos
# Relocatable DXR stores TEXT-relative addresses before loading.
expected=[(0o200040000000 | (len(seq)+1+offsets[lits.index(x)]))
          for x in seq]
expected.append(0o254000000000)
expected+=values
(w/"image-v1.binwords").write_bytes(b"".join(struct.pack("<Q",x) for x in expected))
