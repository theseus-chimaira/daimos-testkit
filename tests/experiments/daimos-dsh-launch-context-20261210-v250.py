#!/usr/bin/env python3
"""Compare a shared synchronous launch parameter view with repeated arguments."""
from pathlib import Path
import shutil,sys,re
src,dst=map(Path,sys.argv[1:3]);variant=sys.argv[3];assert variant in ('view','partial')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
a=s.index('static int\ndsh_build_request_v228(');b=s.index('/* Existing normal packet interface',a)
t=s[a:b];start=t.index('{'); body=t[start:]
fields=[('struct dsh_state *','st'),('const kword_t *','path'),('unsigned int ','argc'),('kword_t **','counted'),('int ','infd'),('int ','outfd'),('unsigned int ','fdmask'),('unsigned int ','pgrp_mode'),('unsigned int ','pgrp'),('unsigned int ','sections')]
if variant=='partial': fields=fields[4:]
struct='struct dsh_launch_view_v250 {\n'+''.join('        '+ty+n+';\n' for ty,n in fields)+'};\n\n'
# Preserve local argc, which the snapshot builder updates after encoding.
if variant=='view':
 body=body.replace('        unsigned int used;', '        unsigned int argc=req->argc;\n        unsigned int used;',1)
for ty,n in fields:
 if n!='argc':body=re.sub(r'\b'+n+r'\b', 'req->'+n,body)
 if n=='st':body=body.replace('req->st->','req->st->')
# Avoid replacement in a comment or struct member name (no such members in this body).
args='kword_t *block,unsigned int limit,'
if variant=='partial': args+='struct dsh_state *st,const kword_t *path,unsigned int argc,kword_t **counted,'
s=s[:a]+struct+'static int\ndsh_build_view_v250('+args+'\n    const struct dsh_launch_view_v250 *req)\n'+body+s[b:]
old='''        dsh_build_request_v228(b,l,s,(const kword_t *)(p),a,v,i,o,f,m,g,0U)'''
assert s.count(old)==1
if variant=='view': new='        dsh_build_view_v250(b,l,&(struct dsh_launch_view_v250){s,(const kword_t *)(p),a,v,i,o,f,m,g,0U})'
else: new='        dsh_build_view_v250(b,l,s,(const kword_t *)(p),a,v,&(struct dsh_launch_view_v250){i,o,f,m,g,0U})'
s=s.replace(old,new)
a=s.index('static int\ndsh_launch_request_v228(');b=s.index('\n#define dsh_launch_path',a);t=s[a:b]
t=t.replace('        kword_t *block;','        struct dsh_launch_view_v250 req;\n        kword_t *block;',1)
marker='        block = dsh_run_block;';t=t.replace(marker,''.join('        req.'+n+'='+n+';\n' for ty,n in fields)+marker,1)
for cap in ('DSH_RUN_LOCAL_WORDS','(unsigned int)words'):
 old='dsh_build_request_v228(block, '+cap+', st, path,\n'+('            ' if cap=='DSH_RUN_LOCAL_WORDS' else '                    ')+'argc, counted, infd, outfd, fdmask, pgrp_mode, pgrp,sections)'
 assert t.count(old)==1
 new='dsh_build_view_v250(block, '+cap+(', st,path,argc,counted,&req)' if variant=='partial' else ',&req)')
 t=t.replace(old,new)
s=s[:a]+t+s[b:];p.write_text(s)
