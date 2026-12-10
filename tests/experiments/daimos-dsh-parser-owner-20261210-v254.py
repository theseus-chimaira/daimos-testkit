#!/usr/bin/env python3
"""Keep parser counters in the parser, not the retained arena owner."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('dead','local')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh.h';s=p.read_text();a=s.index('struct dsh_script {');b=s.index('\nvoid dsh_s6_clear',a)
t=s[a:b];assert '        unsigned int words;\n' in t;t=t.replace('        unsigned int words;\n','').replace('{ 0, 0U, 0U, 0U }','{ 0, 0U, 0U }')
if v=='local':t=t.replace('        unsigned int ntokens;\n        unsigned int depth;\n','').replace('{ 0, 0U, 0U }','{ 0 }')
p.write_text(s[:a]+t+s[b:])
p=d/'dsh_exec.c';s=p.read_text();s=s.replace('script->words=script->ntokens=script->depth=0;','script->ntokens=script->depth=0;').replace('script->ntokens=script->depth=script->words=0;','script->ntokens=script->depth=0;')
if v=='local':s=s.replace('                script->ntokens=script->depth=0;\n','').replace('        script->ntokens=script->depth=0;\n','')
p.write_text(s)
if v=='local':
 p=d/'dsh_postfix_parse_v197.c';s=p.read_text().replace('        unsigned int pos;','        unsigned int pos,ntokens,depth;').replace('        struct dsh_script *script=p->input->script;\n','').replace('script->ntokens','p->ntokens').replace('script->depth','p->depth').replace('        p.pos=0;','        p.pos=p.ntokens=p.depth=0;');p.write_text(s)
