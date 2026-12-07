"""Generate exact opcode and relocation reference for staged DAS."""
from pathlib import Path
import struct
import sys
w=Path(sys.argv[1])
rows=[(n,int(v,8)) for n,v in
      (line.split() for line in
       (Path(__file__).parent/"oracle-v17.tsv").read_text().splitlines())]
assert len(rows)==414
source=".TEXT\n.ENTRY START\nSTART:\n"
image=[]
for i,(n,info) in enumerate(rows):
    # Both instruction and word-expression paths; fold only mnemonics.
    spelling=n.lower() if i%2 else n
    source+=(".WORD " if i%3==0 else "")+spelling+" 0\n"
    image.append(((info&511)<<27)|(4<<23 if n=="HALT" else 0))
# These near misses must stay ordinary symbols in both passes.
bad=("ADDQ","ANDCZ","HLLB","TRNI","FADI","FADRS",
     "CAIBE","JUMPI","DMOVEX","PMOVEI","UMOVEB","XMOVEJ")
for i,n in enumerate(bad):
    source+=".EQU "+n+","+str(i+1)+"\n.WORD "+n+"\n"
    image.append(i+1)
# Selected aliases and I/O must remain on their original dispatch paths.
for n,op,ac in (("JRSTF",0o254,2),("JEN",0o254,10),
                ("JCRY0",0o255,4),("JCRY1",0o255,2)):
    source+=n+" 0\n"
    image.append((op<<27)|(ac<<23))
for i,n in enumerate(("BLKI","DATAI","BLKO","DATAO","CONO","CONI","CONSZ","CONSO")):
    source+=n+" 0,0\n"
    image.append((7<<33)|(i<<23))
source+="JRST START\n"
image.append(0o254000000000)
(w/"OPFAM.s").write_text(source,encoding="ascii")
b=source.encode("ascii");b+=b"\0"*(-len(b)%5)
(w/"OPFAM.A").write_bytes(b"".join(struct.pack("<Q",
    sum(c<<(29-7*j) for j,c in enumerate(b[i:i+5])))
    for i in range(0,len(b),5)))
(w/"image-v1.binwords").write_bytes(b"".join(struct.pack("<Q",x) for x in image))
print(len(image),"independent image words")
