"""Generate exact symbol spelling, collision and 36-bit value oracles."""
from pathlib import Path
import struct
import sys
w=Path(sys.argv[1])
mask=(1<<36)-1
def hash_name(name):
    h=0
    for ch in name:
        h=(h*33+ord(ch))&mask
    return h
def bucket(name):
    return hash_name(name)&63
def cache(name):
    h=hash_name(name)
    return (h^(h>>18))%7
names=["Case","CASE","case","_DOLLAR$","A.B","A"*62+"B","A"*62+"C"]
# Force bucket and direct-cache collisions among distinct names.
i=0
while len(names)<31:
    n="COLLIDE%04d"%i
    i+=1
    if bucket(n)==bucket("Case") and cache(n)==cache("Case"):
        names.append(n)
# Alternate full-word values and small values.
values=[((i+1)*0o7135713571)&mask for i in range(len(names))]
source=".TEXT\n.ENTRY START\n"
source+="".join(".EQU "+n+",0"+format(v,"o")+"\n" for n,v in zip(names,values))
source+="START:\n"
seq=list(range(len(names)))+list(reversed(range(len(names))))+list(range(0,len(names),2))
source+="".join(".WORD "+names[i]+"\n" for i in seq)
source+="JRST START\n"
(w/"SYMPACK.s").write_text(source,encoding="ascii")
b=source.encode("ascii")
b+=b"\0"*(-len(b)%5)
(w/"SYMPACK.A").write_bytes(b"".join(struct.pack("<Q",
    sum(c<<(29-7*j) for j,c in enumerate(b[i:i+5])))
    for i in range(0,len(b),5)))
image=[values[i] for i in seq]+[0o254000000000]
(w/"image-v1.binwords").write_bytes(b"".join(struct.pack("<Q",x) for x in image))
print(len(names),"names;",len(image),"image words")
