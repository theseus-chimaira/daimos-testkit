#!/usr/bin/env python3
"""Compare packed character classes and native-word bitsets on V233."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('packed','bits')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
ops=dict(zip(";&!<>()",(2,3,4,5,6,8,9)))
classes=[ops.get(chr(c),0) | (16 if 65<=c<=90 or c==95 else 0) |
         (32 if 48<=c<=57 else 0) for c in range(32,96)]
def octal(n):
    return '0%012oUL'%n
p=d/'dsh_lex.c'
s=p.read_text()
a=s.index('static int\ndsh_operator(')
b=s.index('static int\ndsh_add_word(',a)
if variant=='packed':
    s=s[:a]+'''static int
dsh_operator(int ch)
{
        return dsh_charclass_v234(ch)&15;
}

'''+s[b:]
    words=[]
    for i in range(0,64,6):
        w=0
        for c in (classes[i:i+6]+[0]*6)[:6]:
            w=(w<<6)|c
        words.append(w)
    code='''/* One counted SIXBIT record of six-bit class values. Reuse
 * the existing native record accessor; EOF is not a class. */
int
dsh_charclass_v234(int ch)
{
        static const kword_t classes[]={64UL,
            '''+',\n            '.join(octal(w) for w in words)+'''};
        if(ch<32 || ch>95) return 0;
        return dsh_record_get(classes,(unsigned int)(ch-32))-32;
}
'''
else:
    # Keep direct operator dispatch; shared name-start/digit bitmap
    # covers only the expansion predicates that use these classes.
    masks=[]
    for flag in (16,32):
        masks.extend(sum(1<<(j%32) for j in range(i,i+32)
                         if classes[j]&flag) for i in (0,32))
    code='''/* Two 32-position lanes per class; no host-width assumption. */
int
dsh_charclass_v234(int ch)
{
        static const kword_t bits[]={'''+', '.join(octal(x) for x in masks)+'''};
        unsigned int i;
        kword_t bit;
        if(ch<32 || ch>95) return 0;
        i=(unsigned int)(ch-32);
        bit=1UL<<(i&31U);
        i>>=5;
        return ((bits[i]&bit)?16:0)|((bits[i+2U]&bit)?32:0);
}
'''
p.write_text(s)
p=d/'dsh_env.c'
s=p.read_text()
a=s.index('static int\ndsh_name_char(')
b=s.index('/* Borrow a canonical',a)
s=s[:a]+'''static int
dsh_name_char(int ch,int first)
{
        return dsh_charclass_v234(ch)&(first?16:48);
}

'''+s[b:]
s=s.replace("if (ch >= '0' && ch <= '9') {","if (dsh_charclass_v234(ch)&32) {")
p.write_text(s)
p=d/'dsh_s6.c'
p.write_text(p.read_text()+'\n'+code)
p=d/'dsh.h'
s=p.read_text()
i=s.rindex('#endif')
s=s[:i]+'int dsh_charclass_v234(int ch);\n'+s[i:]
p.write_text(s)
