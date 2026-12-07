"""Exact image/relocation oracle for compact native keyword scanning."""
from pathlib import Path
import struct
import sys
w=Path(sys.argv[1])
longname="L"+"a"*62
# Keep the quoted text and labels case-sensitive; only keywords fold.
src=(".tExT  \n\t.eNtRy Start\n"
     "Start \t :  mOvEi 1,0xABC   ; comment\n"
     "\t.WoRd 0b1010\t\n"
     ".wOrD 0d19\n"
     ".wOrD 0o31\n"
     "Case  : .word 0\n"
     "case\t: .word 1\n"
     +longname+" \t : .word 2\n"
     ".word Case\n.word case\n.word "+longname+"\n"
     ".iF 1\n.RePt 2\n.word 3\n.EnDr\n"
     ".eLsE\n.word 4\n.EnDiF\n"
     ".iRp N,5,6\n.word \\N\n.EnDr\n"
     "  jRsT Start  \t\n")
(w/"LEXER.s").write_text(src,encoding="ascii")
b=src.encode("ascii")
b+=b"\0"*(-len(b)%5)
(w/"LEXER.A").write_bytes(b"".join(struct.pack("<Q",
    sum(c<<(29-7*j) for j,c in enumerate(b[i:i+5])))
    for i in range(0,len(b),5)))
image=[0o201040000000|0xABC,10,19,0o31,0,1,2,4,5,6,3,3,5,6,0o254000000000]
(w/"image-v1.binwords").write_bytes(b"".join(struct.pack("<Q",x) for x in image))
