#!/usr/bin/env python3
"""Keep the existing inline argv payload live when additional heap is needed."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3];assert v in ('control','split')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/Makefile';s=p.read_text();s=s.replace(' -DDSH_NATIVE_ARGV_V204','').replace(' dsh/dsh_argv_pdp6_v87.s','');p.write_text(s)
if v=='split':
 p=dst/'userland/dsh/dsh_exec.c';s=p.read_text();s=s.replace('unsigned int used, capacity, argc;', 'unsigned int used, capacity, argc, local_used;');s=s.replace('v->data = v->local;\n        v->used = v->argc = 0U;\n        v->capacity = DSH_ARGV_LOCAL_WORDS;', 'v->data = 0;\n        v->used = v->argc = v->capacity = v->local_used = 0U;');a=s.index('static int\ndsh_argv_store(');b=s.index('\n/* Insert a result',a);s=s[:a]+'''/* Only owned, non-null index entries can be classified. */
static int
dsh_argv_local_v279(const struct dsh_argv *v,const kword_t *p)
{
        return (unsigned long)p >= (unsigned long)v->local &&
            (unsigned long)p < (unsigned long)(v->local+DSH_ARGV_LOCAL_WORDS);
}

static int
dsh_argv_store(struct dsh_argv *v,unsigned int slot,
    const struct dsh_s6 *word)
{
        unsigned int n=1U+(word->len+5U)/6U,need,i;
        kword_t *p;
        if(n<=DSH_ARGV_LOCAL_WORDS-v->local_used) {
                p=v->local+v->local_used;
                if(dsh_s6_pack(word,p,n)) return -1;
                v->local_used+=n;
        } else {
                need=v->used+n;
                if(need>v->capacity) {
                        need=(need+15U)&~15U;
                        if(!dsh_heap_grow(v->data,need)) {
                                p=dsh_heap_alloc(need);
                                if(!p) return -1;
                                for(i=0;i<v->used;++i) p[i]=v->data[i];
                                for(i=0;i<v->argc;++i)
                                        if(v->index[i] && !dsh_argv_local_v279(v,v->index[i]))
                                                v->index[i]=p+(v->index[i]-v->data);
                                dsh_heap_free(v->data);
                                v->data=p;
                        }
                        v->capacity=need;
                }
                p=v->data+v->used;
                if(dsh_s6_pack(word,p,n)) return -1;
                v->used+=n;
        }
        v->index[slot]=p;
        return 0;
}
'''+s[b:];a=s.index('static void\ndsh_argv_erase(');b=s.index('\n#endif',a);s=s[:a]+'''static void
dsh_argv_erase(struct dsh_argv *v,unsigned int slot)
{
        kword_t *p=v->index[slot],*q,*end;
        int local=dsh_argv_local_v279(v,p);
        unsigned int *used=local?&v->local_used:&v->used;
        unsigned int i,n=1U+(p[0]+5U)/6U;
        end=(local?v->local:v->data)+*used;
        for(q=p;q<end-n;++q) *q=q[n];
        *used-=n;
        for(i=slot+1U;i<v->argc;++i) v->index[i-1U]=v->index[i];
        --v->argc;
        for(i=0;i<v->argc;++i)
                if(dsh_argv_local_v279(v,v->index[i])==local && v->index[i]>p)
                        v->index[i]-=n;
}
'''+s[b:];s=s.replace('if (v.data != v.local)','if (v.data)');p.write_text(s)
