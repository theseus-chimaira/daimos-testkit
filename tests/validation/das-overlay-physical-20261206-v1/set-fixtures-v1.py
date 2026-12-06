"""SET-aware canonicalizer cases; compare exact legacy output."""
import pathlib
import struct
import sys
w = pathlib.Path(sys.argv[1])
cases = {
    "SETMIX": """.TEXT
.ENTRY START
START: MOVE 1,[1]
.SET X,3
MOVE 2,[X]
.SET X,4
MOVE 3,[X]
.EQU A,5
MOVE 4,[X+A]
.DATA
.WORD X
""",
    "SETTEXT": """.TEXT
.ENTRY START
START: MOVE 1,[SIXBIT /X/]
.SET X,7
MOVE 2,[SIXBIT /X/]
MOVE 3,[X]
.SET X,10
MOVE 4,[POINT 7,TEXT,6]
MOVE 5,[X]
.DATA
TEXT: .ASCIZ /X/
""",
}
def write(path, values):
    path.write_bytes(b"".join(struct.pack("<Q", x) for x in values))
for name, text in cases.items():
    raw = text.encode("ascii")
    raw += b"\0" * (-len(raw) % 5)
    write(w/(name+".A"), [sum(c << (29-7*j) for j,c in
        enumerate(raw[i:i+5])) for i in range(0,len(raw),5)])
    words = []
    for line in text.splitlines():
        raw = line.encode("ascii")
        words.append((1 << 30) | len(raw))
        raw += b" " * (-len(raw) % 6)
        for i in range(0,len(raw),6):
            words.append(sum((c-32) << (30-6*j) for j,c in
                enumerate(raw[i:i+6])))
    write(w/(name+".S"), words)
