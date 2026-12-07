#!/usr/bin/env python3
"""Compile a private V60 executor specialized for the V62 postfix body.
This is a native object sizing experiment, not a qualified guest build.
Keep the existing index-based executor interfaces for a conservative
comparison. No V60 object or production source is modified.
"""
from pathlib import Path
import sys,shlex,subprocess,struct
source,out,repo,log=map(Path,sys.argv[1:])
here=Path(__file__).resolve().parent
s=source.read_text().replace('daimos-dsh-ir-parser-20261207-v57.h',
                            'daimos-dsh-postfix-20261207-v62.h')
a=s.index('/* Trusted parser-emitted relative records.')
b=s.index('static const kword_t *\nir58_arg(',a)
s=s[:a]+'''/* Trusted postfix bodies have a trailing root. */
static unsigned int
ir58_child(const kword_t *base,const kword_t *node,unsigned int slot)
{
        const kword_t *child=pf62_child(node,slot);
        return child ? (unsigned int)(child-base) : DSH_NONE;
}

'''+s[b:]
s=s.replace('        ++node;\n        while(i--)','        node=PF62_START(node);\n        while(i--)')
a=s.index('/* Both stored functions and worker frames');b=s.index('static int\ndsh_define_function(',a)
s=s[:a]+s[b:]
s=s.replace('unsigned int needed, low, high, root, words, name_words;', 'unsigned int needed, root, words, name_words;\n        const kword_t *start;')
s=s.replace('''        if (ir60_extent(nodes,root,&low,&high,&needed))
                return DSH_ERROR;''','''        needed=PF62_COUNT(nodes[root]);
        words=PF62_SPAN(nodes[root]);
        start=nodes+root+1U-words;''',1)
s=s.replace('        words = high-low+1U;\n','',1)
a=s.index('        /* Word zero holds the slice');b=s.index('        saved_name = body+words;',a)
s=s[:a]+'''        for(i=0U;i<words;++i)
                body[i]=start[i];
'''+s[b:]
s=s.replace('(unsigned int)(fn->nodes[0]>>10U)','(unsigned int)(fn->name-fn->nodes)-1U')
s=s.replace('const kword_t *p = n+1U;', 'const kword_t *p = PF62_START(n);').replace('p = a+1U;', 'p = PF62_START(a);')
s=s.replace('nodes+stages[i]+1U','PF62_START(nodes+stages[i])')
a=s.index('/* Validate the exact bounded shape');b=s.index('/* Source workers previously evaluated',a)
codec=(here/'daimos-dsh-postfix-20261207-v62.c').read_text()
s=s[:a]+codec+'\n'+s[b:]
s=s.replace('        unsigned int low,high,used;\n        int rc;', '        int rc;',1)
s=s.replace('''        if(ir60_extent(body,root,&low,&high,&used))
                return DSH_ERROR;
        dsh_nodes_active=used;''','''        dsh_nodes_active=PF62_COUNT(body[root]);''')
a=s.index('int\ndsh_ir_worker_v59(');b=s.index('static int\ndsh_exec_background_group(',a)
s=s[:a]+'''int
dsh_ir_worker_v62(struct dsh_state *st)
{
        kword_t header,extra,*body;
        unsigned int words;
        int rc=DSH_ERROR;
        if(ir59_transfer(0,&header,1U,0) ||
            !header || header>PF62_MAX_WORDS)
                return DSH_ERROR;
        words=(unsigned int)header;
        body=dsh_heap_alloc(words);
        if(!body)
                return DSH_ERROR;
        if(!ir59_transfer(0,body,words,0) &&
            dsys_read_words(0,&extra,1U)==0 &&
            !pf62_validate(body,words))
                rc=ir60_run_records(st,body,words-1U);
        dsh_heap_free(body);
        return rc;
}

'''+s[b:]
s=s.replace('kword_t pair, header[2];\n        unsigned int root,low,high,used;', 'kword_t pair, header;\n        unsigned int root;')
s=s.replace('''        if(ir60_extent(nodes,root,&low,&high,&used))
                return DSH_ERROR;
        header[0]=high-low+1U;
        header[1]=root-low+1U;''','''        header=PF62_SPAN(nodes[root]);''')
s=s.replace('''        rc=ir59_transfer(write_fd,header,2U,1);
        if(!rc)
                rc=ir59_transfer(write_fd,(kword_t *)(nodes+low),
                    high-low,1);''','''        rc=ir59_transfer(write_fd,&header,1U,1);
        if(!rc)
                rc=ir59_transfer(write_fd,(kword_t *)PF62_START(nodes+root),
                    (unsigned int)header,1);''')
s=s.replace('IR57_TYPE','PF62_TYPE').replace('IR57_ARGC','PF62_ARGC').replace('IR57_FLAGS','PF62_SIMPLE_FLAGS').replace('ir57_parse','pf62_parse')
s=s.replace('reserve = script->words+capacity+1U;', 'reserve = script->words+capacity;')
# A new wire format must have a different private mode tag.
def sixword(t):
    return sum((ord(c)-32)<<(30-6*i) for i,c in enumerate(t))
tag='-IR-V62'
rec=', '.join([str(len(tag))+'UL']+[oct(sixword(tag[i:i+6])).replace('0o','0')+'UL' for i in range(0,len(tag),6)])
s=s.replace('7UL, 0155162156625UL, 0310000000000UL',rec)
assert 'ir60_extent' not in s and 'IR57_' not in s and 'ir57_parse' not in s
p=out/'executor-v62.c'
with p.open('x') as f:f.write(s)
line=next(l for l in log.read_text().splitlines() if ' -S dsh/dsh_exec.c ' in l)
args=shlex.split(line)
args[args.index('-S')+1]=str(p)
asm=p.with_suffix('.s')
args[args.index('-o')+1]=str(asm)
args[1:1]=['-I'+str(repo/'userland/dsh'),'-I'+str(here)]
subprocess.run(args,cwd=repo/'userland',check=True)
obj=asm.with_suffix('.dobj')
subprocess.run(['das','-F','-C','-L',str(p.with_suffix('.labels')),'-O',str(obj),str(asm)],check=True)
h=struct.unpack('<5Q',obj.read_bytes()[:40])
print('V62 executor TEXT',h[1]>>18,'DATA',h[1]&0o777777,'BSS',h[2]>>18)
