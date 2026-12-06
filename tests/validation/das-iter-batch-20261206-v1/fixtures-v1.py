"""Iterator values, delimiter handling, empty lists and nested shadowing."""
from pathlib import Path
import struct
import sys
w = Path(sys.argv[1])
def a7(name, text):
    b = text.encode("ascii")
    b += b"\0" * (-len(b) % 5)
    (w / name).write_bytes(b"".join(struct.pack("<Q",
        sum(c << (29 - 7*j) for j,c in enumerate(b[i:i+5])))
        for i in range(0,len(b),5)))
head = ".TEXT\n.ENTRY START\nSTART: MOVEI 1,1\n"
tail = "JRST START\n"
# A trailing comma is not another value; an interior empty field is.
source = r""".IRP X,1,,2,
.WORD 0\X
.ENDR
.IRP X
.WORD 0\X
.ENDR
.IRP X,"3","4",(5+6)
.WORD \X
.ENDR
.IRP X,"1,2","3,4"
.LONG \X
.ENDR
.IRP X,[MOVEI 1,2],[MOVEI 1,3]
MOVE 2,\X
.ENDR
.IRPC C,"A B,C"
.SIXBIT /\C/
.ENDR
.IRPC C
.SIXBIT /\C/
.ENDR
.IRPC C,""
.WORD 999
.ENDR
.IRP X,7,8
.WORD \X
.IRP X,1,2
.WORD \X
.ENDR
.WORD \X
.ENDR
"""
# IRPC quoted empty text (two quotes, not absent text) iterates zero times.
expected = (".WORD 1\n.WORD 0\n.WORD 2\n.WORD 0\n"
    ".WORD 3\n.WORD 4\n.WORD (5+6)\n"
    ".LONG 1,2\n.LONG 3,4\n"
    "MOVE 2,[MOVEI 1,2]\nMOVE 2,[MOVEI 1,3]\n"
    + "".join(".SIXBIT /"+x+"/\n" for x in "A B,C")
    + ".SIXBIT //\n"
    + ".WORD 7\n.WORD 1\n.WORD 2\n.WORD 7\n"
    + ".WORD 8\n.WORD 1\n.WORD 2\n.WORD 8\n")
# Nested iterator names follow the existing source expansion semantics.
a7("ITEDGE.A",head+source+tail)
(w/"ITEDGE.s").write_text(head+expected+tail,encoding="ascii")
for name,body in (
    ("ITBAD1",r".IRP X,1,(2,3"),
    ("ITBAD2",'.IRPC X,"AB'),
    ("ITBAD3",r".IRP X,1,2]"),
):
    a7(name+".A",head+body+"\n.WORD 0\n.ENDR\n"+tail)
