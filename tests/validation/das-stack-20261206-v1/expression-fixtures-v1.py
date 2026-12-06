"""Generate valid expressions at increasing nesting depth within line limits."""
from pathlib import Path
import struct
import sys
w=Path(sys.argv[1])
def a7(name,text):
    b=text.encode("ascii")
    b+=b"\0"*(-len(b)%5)
    (w/name).write_bytes(b"".join(struct.pack("<Q",
        sum(c<<(29-7*j) for j,c in enumerate(b[i:i+5])))
        for i in range(0,len(b),5)))
head=".TEXT\n.ENTRY START\nSTART: MOVEI 1,1\n"
tail="JRST START\n"
for depth in (4,8,16,32,64,100):
    a7(f"EXPR{depth}.A", head+".WORD "+"("*depth+"1"+")"*depth+"\n"+tail)
for depth in (16,64,200):
    a7(f"UNARY{depth}.A",head+".WORD "+"-"*depth+"1\n"+tail)
(w/"EXPR.s").write_text(head+".WORD 1\n"+tail,encoding="ascii")
