#!/usr/bin/env python3
"""V206 pressure witness without the removed SET builtin.

Use the source path, not a quoted -C or ECHO argument over 64 chars.
The parent retains variables and aliases across SOURCE evaluations.
"""
from pathlib import Path
import struct
import sys

w = Path(sys.argv[1])

def text_file(name, lines):
    with (w/name).open('wb') as f:
        for line in lines:
            assert len(line) <= 180
            assert all(32 <= ord(ch) <= 95 for ch in line)
            words = [(1 << 30) | len(line)]
            for i in range(0, len(line), 6):
                word = 0
                for j, ch in enumerate(line[i:i+6]):
                    word |= (ord(ch)-32) << (30-6*j)
                words.append(word)
            f.write(struct.pack('<'+'Q'*len(words), *words))

value = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01'
assert len(value) == 64
mode = sys.argv[2] if len(sys.argv)>2 else 'repeated'
assert mode in ('repeated','distinct')
text_file('value.s6rec',[value])
text_file('short.s6rec',[value[:-1]])
fill = ['READ A < /CONFIG/V206'+('VAL' if mode=='repeated' else 'SHORT')+'; ECHO V103-A:$?']
for i in range(55):
    name = 'V%02d'%i+'N'*61
    fill.append('READ '+name+' < /CONFIG/V206VAL; ECHO V103-V%02d:$?'%i)
for i in range(8):
    fill.append('ALIAS Z%d=ECHO; ECHO V103-Z%d:$?'%(i,i))
text_file('fill.s6rec', fill)
text_file('inner.s6rec', ['F'+(' $A'*23 if mode=='repeated' else ''.join(' '+chr(65+i)+'$A' for i in range(23)))])
text_file('outer.s6rec', ['SOURCE /CONFIG/V103IN'])
print('probe v103-fill\ncommand SOURCE /CONFIG/V103FILL')
for line in fill:
    print('line ^'+line.split('ECHO ')[-1].replace('$?','0')+'$')
print('end')
print('probe v103-function\ncommand DEF F DO ECHO N:$# DONE\nend')
print('probe v103-nested\ncommand SOURCE /CONFIG/V103OUT; ECHO RC:$?\nline ^N:23$\nline ^RC:0$\nend')
print('probe v103-ps\ncommand PS\nline ^[0-9]+ [0-9]+ [0-9]+ [0-9]+ .*PS[ ]*$\nend')
