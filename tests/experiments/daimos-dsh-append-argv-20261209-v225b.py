#!/usr/bin/env python3
"""V225 append-only vector with private slot tags in record headers."""
from pathlib import Path
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-append-argv-20261209-v225.py')),str(src),str(dst)],check=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
a=s.index('#define DSH_ARGV_LOCAL_WORDS')
b=s.index('static int\ndsh_has_wild(',a)
t=s[a:b].replace('#define DSH_ARGV_UNUSED_V225 ((kword_t)-1)\n','')
t=t.replace('        int i;\n        v->data=v->local;','        v->data=v->local;',1)
t=t.replace('        for(i=0;i<(int)DSH_MAX_ARGS;++i)\n                v->slots.offset[i]=DSH_ARGV_UNUSED_V225;\n','')
a2=t.index('        int r,w,i,n,j;')
b2=t.index('        v->used=w;',a2)
t=t[:a2]+'''        int r,w,n,j,slot;
        kword_t h;
        if(!v->dirty) return;
        w=0;
        for(r=0;r<v->used;r+=n) {
                h=v->data[r];
                n=1+((int)(h&0777777UL)+5)/6;
                slot=(int)(h>>18);
                if(!slot) continue;
                v->slots.offset[slot-1]=(kword_t)w;
                if(r!=w)
                        for(j=0;j<n;++j) v->data[w+j]=v->data[r+j];
                w+=n;
        }
'''+t[b2:]
t=t.replace('        v->slots.offset[slot]=(kword_t)v->used;','        v->data[v->used]|=(kword_t)(slot+1)<<18;\n        v->slots.offset[slot]=(kword_t)v->used;')
t=t.replace('        v->slots.offset[v->first++]=DSH_ARGV_UNUSED_V225;','        v->data[v->slots.offset[v->first++]]&=0777777UL;')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_glob_argv(');b=s.index('/* -1 means unchanged',a)
t=s[a:b].replace('                v->slots.offset[i]=DSH_ARGV_UNUSED_V225;\n','')
t=t.replace('                        v->slots.offset[v->argc++]=offset;','''                        v->data[offset]=(v->data[offset]&0777777UL)|
                            ((kword_t)(v->argc+1)<<18);
                        v->slots.offset[v->argc++]=offset;''')
t=t.replace('                v->dirty=1;','                v->data[offset]&=0777777UL;\n                v->dirty=1;',1)
t=t.replace('        for(i=v->argc-1;i>=0;--i)\n                v->slots.index[i]=v->data+v->slots.offset[i];','''        for(i=v->argc-1;i>=0;--i) {
                offset=v->slots.offset[i];
                v->data[offset]&=0777777UL;
                v->slots.index[i]=v->data+offset;
        }''')
s=s[:a]+t+s[b:]
p.write_text(s)
