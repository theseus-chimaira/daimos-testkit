#!/usr/bin/env python3
"""Generate bounded valid and deliberately malformed native word streams.
Use only private guest fixtures; a malformed stream must never execute.
"""
from pathlib import Path
import struct,sys
out=Path(sys.argv[1])
out.mkdir()
def record(s):
    assert len(s)<=64
    return [len(s)|(1<<18)]+[sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(s[i:i+6])) for i in range(0,len(s),6)]
def frame(p,root=1):
    return [len(p)+1,root]+p
def write(name,words):
    (out/name).write_bytes(b''.join(struct.pack('<Q',w) for w in words))
valid=[1|(2<<5)]+record('ECHO')+record('IR-WIRE-VALID')
bad=[1|(2<<5)]+record('ECHO')+record('IR-BAD-EXECUTED')
write('VALID',frame(valid))
write('WIDE',frame([1|(2<<5)]+record('ECHO')+record('ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKL')))
write('TRUNC',frame(bad)[:-1])
write('TRAIL',frame(bad)+[0])
write('ROOT',frame(bad,0))
write('SIZE',[530,1])
# LIST with two links pointing to the same executable SIMPLE node.
# Link offsets are modular and relative to the final node header.
offset=len(bad)+1
delta=(1-offset)&1023
write('ALIAS',frame(bad+[2|(delta<<10)|(delta<<20)],offset))
write('CYCLE',frame([6|(1<<10),6|(1023<<10)]))
write('MASK',frame([1|(1<<5),(1<<18)|(16<<23)]))
write('TYPE',frame([15|(1<<5)]+record('A')))
write('RESERVED',frame([bad[0]|(1<<35)]+bad[1:]))
# Thirteen-node top-level LIST: a following SOURCE needs five nodes.
# The worker must release the logical node budget between records.
body=[]
root=None
for args in [['TRUE']]*6+[['SOURCE','/CONFIG/IR59SRC']]:
    n=len(body)+1
    body.append(1|(len(args)<<5))
    for arg in args:
        body.extend(record(arg))
    if root is None:
        root=n
    else:
        pc=len(body)+1
        body.append(2|(((root-pc)&1023)<<10)|(((n-pc)&1023)<<20))
        root=pc
write('SOURCE',frame(body,root))
