"""Interleave expansion, retained IR, literal lookup and a full output queue."""
from pathlib import Path
import struct
import sys
w = Path(sys.argv[1])
def a7(name, text):
    b = text.encode("ascii")
    b += b"\0" * (-len(b) % 5)
    (w / name).write_bytes(b"".join(struct.pack("<Q",
        sum(c << (29 - 7*j) for j, c in enumerate(b[i:i+5])))
        for i in range(0, len(b), 5)))

head = ".TEXT\n.ENTRY START\nSTART: MOVEI 1,1\n"
# 235-character statement: cross many packed record words, without
# depending on deep expression recursion. Long and short literal keys
# both participate in deduplication.
longline = "MOVE 1,[" + "0+"*112 + "7]\n"
body = (".MACRO PUT V\nMOVE 1,[\\V]\n.ENDM\n"
        ".REPT 2\n.IRP X,1,2,3\nPUT \\X\n.ENDR\n.ENDR\n"
        + longline + "MOVE 2,[SIXBIT /DAS/]\n")
ordinary = "".join(f"MOVE 3,[{i % 7 + 1}]\n" for i in range(80))
tail = "JRST START\n"
a7("PACKMIX.A", head + '.INCLUDE "PACKI.A"\n' + ordinary + tail)
a7("PACKI.A", body)
# Oracle does not depend on the macro/iterator implementation.
expanded = "".join(f"MOVE 1,[{i}]\n" for _ in range(2) for i in (1,2,3))
(w/"PACKMIX.s").write_text(head+expanded+longline+
    "MOVE 2,[SIXBIT /DAS/]\n"+ordinary+tail, encoding="ascii")
