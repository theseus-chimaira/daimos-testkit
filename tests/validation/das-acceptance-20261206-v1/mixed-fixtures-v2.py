"""Generate maximum combined nesting and reader-resumption controls."""
from pathlib import Path
import struct
import sys
w = Path(sys.argv[1])
def a7(name,text):
    b = text.encode("ascii")
    b += b"\0" * (-len(b)%5)
    (w/name).write_bytes(b"".join(struct.pack("<Q",sum(c<<(29-7*j)
        for j,c in enumerate(b[i:i+5]))) for i in range(0,len(b),5)))
def s6(name,text):
    out=[]
    for line in text.splitlines():
        b=line.encode("ascii")
        out.append((1<<30)|len(b))
        b+=b" "*(-len(b)%6)
        for i in range(0,len(b),6):
            out.append(sum((c-32)<<(30-6*j) for j,c in enumerate(b[i:i+6])))
    (w/name).write_bytes(b"".join(struct.pack("<Q",x) for x in out))
head=".TEXT\n.ENTRY START\nSTART: MOVEI 1,1\n"
tail="JRST START\n"
defs="".join(f".MACRO M{i}\n"+(f"M{i+1}\n" if i<7 else ".WORD 123\n")+".ENDM\n" for i in range(8))
a7("MIXED.A",head+defs+'.INCLUDE "MIXI1.A"\n'+tail)
for i in range(1,9):
    a7(f"MIXI{i}.A",f'.INCLUDE "MIXI{i+1}.A"\n' if i<8 else ".REPT 1\n"*8+"M0\n"+".ENDR\n"*8)
a7("ITER8.A",head+"".join(f".IRP X{i},1\n" for i in range(8))+".WORD 123\n"+".ENDR\n"*8+tail)
a7("REPMULT.A",head+".REPT 2\n.REPT 3\n.WORD 123\n.ENDR\n.ENDR\n"+tail)
(w/"REPMULT.s").write_text(head+".WORD 123\n"*6+tail)
# File decoder must resume the same partially consumed word in both
# ASCII7 and SIXBIT, and maintain the C comment state across includes.
a7("RESUME.A",head+'.INCLUDE "RESUMI.A"\n.WORD 456\n/* A */\n'+tail)
a7("RESUMI.A",".WORD 123\n")
s6("RESUME.S",head+'.INCLUDE "RESUMI.S"\n.WORD 456\n/* A */\n'+tail)
s6("RESUMI.S",".WORD 123\n")
(w/"RESUME.s").write_text(head+".WORD 123\n.WORD 456\n"+tail)
