#!/usr/bin/env python3
"""Private postfix worker framing and malformed-record fixtures."""
from pathlib import Path
import struct,sys
out=Path(sys.argv[1])
out.mkdir()
def record(s):
    return [len(s)|(1<<18)]+[sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(s[i:i+6])) for i in range(0,len(s),6)]
def header(t,length,count,argc=0,flags=0):
    return t|(length<<5)|(count<<15)|(argc<<20)|(flags<<25)
def simple(*args):
    p=[w for a in args for w in record(a)]
    return p+[header(1,len(p)+1,1,len(args))]
def write(name,words):
    (out/name).write_bytes(b''.join(struct.pack('<Q',w) for w in words))
def frame(p):
    return [len(p)]+p
good=simple('ECHO','IR-WIRE-VALID')
bad=simple('ECHO','IR-BAD-EXECUTED')
write('VALID',frame(good))
write('WIDE',frame(simple('ECHO','ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKL')))
# Even a complete smaller tree cannot pass a larger declared frame.
write('TRUNC',frame(bad+[header(16,len(bad)+1,2)])[:-1])
write('TRAIL',frame(bad)+[0])
write('SIZE',[529])
write('COUNT',frame(bad[:-1]+[bad[-1]^(1<<15)]))
write('SPAN',frame(bad[:-1]+[bad[-1]^(1<<5)]))
write('RESERVED',frame(bad[:-1]+[bad[-1]|(1<<35)]))
write('MASK',frame([(1<<18)|(16<<23),header(1,2,1,1)]))
write('TYPE',frame(record('A')+[header(15,3,1,1)]))
write('CHILD',frame([header(7,1,1)]))
write('GAP',frame([0]+bad[:-1]+[header(1,len(bad)+1,1,2)]))
# Preserve V60 record-level logical budget across a 13-node list.
body=simple('TRUE')
for count,args in enumerate([['TRUE']]*5+[['SOURCE','/CONFIG/IR62SRC']],start=1):
    body+=simple(*args)
    body+=[header(2,len(body)+1,2*count+1)]
write('SOURCE',frame(body))
