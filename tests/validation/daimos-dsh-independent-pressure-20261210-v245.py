#!/usr/bin/env python3
"""Independent persistent name/value pressure, reusing V206 guest probes."""
from pathlib import Path
import random
import struct
import sys

w=Path(sys.argv[1]); mode=sys.argv[2]
assert mode in ('repeated','distinct')
w.mkdir(parents=True,exist_ok=True)
rng=random.Random(245)
alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
def chars(n): return ''.join(rng.choice(alphabet) for _ in range(n))
def text_file(name,lines):
    with (w/name).open('wb') as f:
        for line in lines:
            assert len(line)<=180 and all(32<=ord(c)<=95 for c in line)
            words=[(1<<30)|len(line)]
            for i in range(0,len(line),6):
                words.append(sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(line[i:i+6])))
            f.write(struct.pack('<'+'Q'*len(words),*words))
value=chars(64 if mode=='repeated' else 63)
text_file('arg.s6rec',[value])
fill=['READ A < /CONFIG/V245ARG; ECHO V245-A:$?']; checks=['V245-A:0']; verify=[]; vals=[]; names=[]
for i in range(55):
    # 63 chars permits a separate dollar prefix inside the 64-char token.
    name='V%02d'%i+chars(60); val=chars(64)
    names.append(name); vals.append(val)
    text_file('v%02d.s6rec'%i,[val])
    fill.append('READ '+name+' < /CONFIG/V245%02d; ECHO V245-V%02d:$?'%(i,i))
    checks.append('V245-V%02d:0'%i)
    verify.append('ECHO $'+name)
assert len(set(names))==len(set(vals))==55
for i in range(8):
    fill.append('ALIAS Z%d=ECHO; ECHO V245-Z%d:$?'%(i,i)); checks.append('V245-Z%d:0'%i)
text_file('fill.s6rec',fill);text_file('verify.s6rec',verify)
text_file('inner.s6rec',['F'+(' $A'*23 if mode=='repeated' else ''.join(' '+chr(65+i)+'$A' for i in range(23)))])
text_file('outer.s6rec',['SOURCE /CONFIG/V245IN'])
print('probe v245-fill\ncommand SOURCE /CONFIG/V245FILL')
for x in checks: print('line ^'+x+'$')
print('end\nprobe v245-verify\ncommand SOURCE /CONFIG/V245VERIFY')
for x in vals: print('line ^'+x+'$')
print('end\nprobe v245-function\ncommand DEF F DO ECHO N:$# DONE\nend')
print('probe v245-nested\ncommand SOURCE /CONFIG/V245OUT; ECHO RC:$?\nline ^N:23$\nline ^RC:0$\nend')
print('probe v245-ps\ncommand PS\nline ^[0-9]+ [0-9]+ [0-9]+ [0-9]+ .*PS[ ]*$\nend')
