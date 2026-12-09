#!/usr/bin/env python3
"""Compare packed builtin metadata against the private V221 minimal tree."""
from pathlib import Path
import re
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('paired','record','mask')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('static int\ndsh_builtin_id(')
b=s.index('/* READ consumes',a)
names=re.findall(r'"([^"]+)"',s[a:b])
assert len(names)==24
masks=dict(EXIT=0,CD=0,UMASK=0,UNSET=2,EXPORT=2,READ=2,
           SHIFT=1,GETOPTS=3,ALIAS=4,UNALIAS=4)
def six(t):
    v=0
    for ch in t.ljust(6):
        v=(v<<6)|(ord(ch)-32)
    return v
def word(v):
    return '0%012oUL'%v
# Keep the enum order and all existing dispatch/status semantics.
if variant=='paired':
    table='static const kword_t dsh_builtin_meta_v224[][2] = {\n'
    for n in names:
        table+='        { %s, %s }, /* %s */\n'%(word(six(n[:6])),
            word(six(n[6:])|(masks.get(n,15)<<4)|len(n)),n)
    table+='};\n\n'
    code='''static int
dsh_builtin_id(const struct dsh_s6 *name)
{
        int len=(int)name->len,shift,i;
        kword_t first,second;
        if(len<1 || len>8) return DSH_BI_NONE;
        first=name->words[0];
        second=(kword_t)len;
        if(len<6) {
                shift=(6-len)*6;
                first=(first>>shift)<<shift;
        } else if(len>6) {
                shift=(12-len)*6;
                second|=(name->words[1]>>shift)<<shift;
        }
        for(i=0;i<24;++i)
                if(first==dsh_builtin_meta_v224[i][0] &&
                    second==(dsh_builtin_meta_v224[i][1]&~0360UL))
                        return i;
        return DSH_BI_NONE;
}

'''
    lookup='(unsigned int)((dsh_builtin_meta_v224[builtin][1]>>4)&15UL)'
else:
    maskwords=[sum(masks.get(n,15)<<(4*j) for j,n in enumerate(names[i:i+9])) for i in range(0,24,9)]
    table='static const kword_t dsh_builtin_masks_v224[] = { '+', '.join(map(word,maskwords))+' };\n\n'
    lookup='(unsigned int)((dsh_builtin_masks_v224[builtin/9] >> ((builtin%9)*4)) & 15UL)'
    if variant=='record':
        table+='static const kword_t dsh_builtin_names_v224[][3] = {\n'
        for n in names:
            table+='        { %dUL, %s, %s }, /* %s */\n'%(len(n),word(six(n[:6])),word(six(n[6:])),n)
        table+='};\n\n'
        code='''static int
dsh_builtin_id(const struct dsh_s6 *name)
{
        int i;
        if(name->len>8U) return DSH_BI_NONE;
        for(i=0;i<24;++i)
                if(dsh_s6_equal_record(name,dsh_builtin_names_v224[i]))
                        return i;
        return DSH_BI_NONE;
}

'''
    else:code=s[a:b]
s=s[:a]+table+code+s[b:]
p.write_text(s)
p=d/'dsh_pipe_worker_v155.h';s=p.read_text()
a=s.index('#if DSH_MINIMAL_PROFILE',s.index('dsh_snapshot_sections_v195('))
b=s.index('#else',a)
s=s[:a]+'''#if DSH_MINIMAL_PROFILE
        if(builtin>=0 && builtin<24)
                return '''+lookup+''';
'''+s[b:]
p.write_text(s)
