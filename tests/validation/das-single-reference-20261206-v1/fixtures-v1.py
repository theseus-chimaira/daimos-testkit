"""Generate deterministic ASCII7 and S6REC test inputs."""
import pathlib
import struct
import sys
w = pathlib.Path(sys.argv[1])
head = '.TEXT\n.ENTRY START\nSTART: MOVEI 1,1\n'
cases = {
    'SIMPLE': head + 'JRST START\n.DATA\n.WORD 1,,2\n.BSS\n.BLOCK 3\n',
    'MACROS': head + '.MACRO M R\nMOVEI \\R,7\n.ENDM\n.REPT 3\nM 1\n.ENDR\n.IRP R,1,2,3\nMOVEI \\R,0\n.ENDR\n.IF 1\n.WORD 3\n.ENDIF\n',
    'FORWARD': head + '.WORD X\n.EQU X,Y+1\n.EQU Y,LATER+2\n.SET R,1\nMOVE 1,[R]\n.SET R,2\nMOVE 2,[R]\nLATER: .WORD 0\n',
    'LITERALS': head + 'MOVE 1,[POINT 7,TEXT,6]\nMOVE 2,[SIXBIT /DAS/]\nMOVE 3,[LATER](2)\n.DATA\nTEXT: .ASCIZ /HELLO/\nLATER: .WORD 3\n',
    'SECTION': head + 'MOVE 1,DATA\n.DATA\nDATA: .WORD START\n.TEXT\n.WORD DATA\n.BSS\nBUFFER: .BLOCK 10\n',
    'LARGE': head + ''.join('L%04d: .WORD START\n' % i for i in range(600)),
    'WORD36': head + '.DATA\n.WORD %WORD36(START,1)\n',
}
def write_words(path, words):
    path.write_bytes(b''.join(struct.pack('<Q', word) for word in words))

for name, text in cases.items():
    raw = text.encode('ascii')
    raw += b'\0' * (-len(raw) % 5)
    write_words(w / (name + '.A'), [
        sum(c << (29 - 7*j) for j, c in enumerate(raw[i:i+5]))
        for i in range(0, len(raw), 5)])
    words = []
    for line in text.splitlines():
        # Backslash is SIXBIT-representable. Every fixture is uppercase.
        raw = line.encode('ascii')
        words.append((1 << 30) | len(raw))
        raw += b' ' * (-len(raw) % 6)
        for i in range(0, len(raw), 6):
            words.append(sum((c - 32) << (30-6*j)
                             for j,c in enumerate(raw[i:i+6])))
    write_words(w / (name + '.S'), words)
