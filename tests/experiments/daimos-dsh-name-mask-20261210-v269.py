#!/usr/bin/env python3
"""Compare a common name predicate and first-character admission."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('predicate','first','both')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh';p=d/'dsh_exec.c';s=p.read_text()
if v in ('predicate','both'):
    p2=d/'dsh_env.c';t=p2.read_text();old='static int\ndsh_name_char(int ch,int first)';assert t.count(old)==1;p2.write_text(t.replace(old,'int\ndsh_name_char_v269(int ch,int first)').replace('dsh_name_char(','dsh_name_char_v269('));p2=d/'dsh.h';t=p2.read_text();old='int dsh_charclass_v234(int ch);';assert t.count(old)==1;p2.write_text(t.replace(old,old+'\nint dsh_name_char_v269(int ch,int first);'));s=s.replace('!(dsh_charclass_v234(ch)&(i?48:16))','!dsh_name_char_v269(ch,i==0U)')
if v in ('first','both'):
    a=s.index('static int\ndsh_name_valid_v208(');b=s.index('\n}',a)+2;t=s[a:b];t=t.replace('        for (i=0U;i<name[0];++i) {','        if (!(dsh_charclass_v234(dsh_record_get(name,0U))&16)) return 0;\n        for (i=1U;i<name[0];++i) {').replace('(i?48:16)','48').replace('dsh_name_char_v269(ch,i==0U)','dsh_name_char_v269(ch,0)');s=s[:a]+t+s[b:]
p.write_text(s)
