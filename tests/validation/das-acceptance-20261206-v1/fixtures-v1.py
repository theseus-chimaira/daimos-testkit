"""Generate native source, independent expanded references and failure cases."""
from pathlib import Path
import struct
import sys
w = Path(sys.argv[1])
def write(name, text):
    b = text.encode("ascii")
    b += b"\0" * (-len(b) % 5)
    (w/name).write_bytes(b"".join(struct.pack("<Q",sum(c<<(29-7*j)
        for j,c in enumerate(b[i:i+5]))) for i in range(0,len(b),5)))
head = ".TEXT\n.ENTRY START\nSTART: MOVEI 1,1\n"
tail = "JRST START\n"
for kind in ("MAC", "REP", "COND", "INC"):
    for depth in (1, 4, 8, 9):
        name = f"{kind}{depth}"
        if kind == "MAC":
            body = "".join(f".MACRO M{i}\n" +
                (f"M{i+1}\n" if i+1<depth else ".WORD 123\n") +
                ".ENDM\n" for i in range(depth))+"M0\n"
        elif kind == "REP":
            body = ".REPT 1\n"*depth+".WORD 123\n"+".ENDR\n"*depth
        elif kind == "COND":
            body = ".IF 1\n"*depth+".WORD 123\n"+".ENDIF\n"*depth
        else:
            body = f'.INCLUDE "{name}I1.A"\n'
            for i in range(1,depth+1):
                write(f"{name}I{i}.A", f'.INCLUDE "{name}I{i+1}.A"\n'
                      if i<depth else ".WORD 123\n")
        write(name+".A",head+body+tail)
write("COND18.A",head+".IF 1\n"*18+".WORD 123\n"+".ENDIF\n"*18+tail)
write("COND19.A",head+".IF 1\n"*19+".WORD 123\n"+".ENDIF\n"*19+tail)
write("BADOP.A",head+"BOGUSOP 1,0\n"+tail)
write("BADREF.A",head+"MOVE 1,UNDEFINED\n"+tail)
write("PARALLEL.A",head+"".join(f"L{i:04d}: .WORD START\n" for i in range(256))+tail)
(w/"DEPTH.s").write_text(head+".WORD 123\n"+tail)
(w/"PARALLEL.s").write_text(head+"".join(f"L{i:04d}: .WORD START\n" for i in range(256))+tail)
