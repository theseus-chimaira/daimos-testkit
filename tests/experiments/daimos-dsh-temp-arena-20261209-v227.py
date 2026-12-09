#!/usr/bin/env python3
"""Private V224 mark/rewind experiment using stable heap-backed chunks.

Persistent allocations and parser caches remain on the ordinary heap.
A failed extension starts another chunk, never moves a published record.
The enclosing mark owns old argv extents after a replacement.
"""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('full','packet')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_heap.h'
s=p.read_text()
a=s.rindex('#endif')
s=s[:a]+'''/* Only nested, synchronous command temporaries use this arena. */
struct dsh_temp_mark_v227 {
        kword_t *chunk;
        unsigned int used;
};
void dsh_temp_mark_v227(struct dsh_temp_mark_v227 *);
void dsh_temp_rewind_v227(const struct dsh_temp_mark_v227 *);
kword_t *dsh_temp_alloc_v227(unsigned int words);
int dsh_temp_grow_v227(kword_t *,unsigned int words);
void dsh_temp_trim_v227(kword_t *,unsigned int words);
'''+s[a:]
p.write_text(s)
p=d/'dsh_heap.c'
s=p.read_text()+'''
/* Chunks are ordinary heap allocations: two private words precede
 * stable temporary records. Exact growth avoids reserved tail slack.
 * Rewind touches only chunks owned by this arena, not the shared BRK
 * or persistent allocations interspersed in the underlying heap. */
struct dsh_temp_chunk_v227 {
        struct dsh_temp_chunk_v227 *prev;
        unsigned int used;
};
static struct dsh_temp_chunk_v227 *dsh_temp_top_v227;

void
dsh_temp_mark_v227(struct dsh_temp_mark_v227 *m)
{
        m->chunk=(kword_t *)dsh_temp_top_v227;
        m->used=dsh_temp_top_v227?dsh_temp_top_v227->used:0;
}

void
dsh_temp_rewind_v227(const struct dsh_temp_mark_v227 *m)
{
        struct dsh_temp_chunk_v227 *p;
        while((kword_t *)dsh_temp_top_v227!=m->chunk) {
                p=dsh_temp_top_v227;
                dsh_temp_top_v227=p->prev;
                dsh_heap_free((kword_t *)p);
        }
        if(dsh_temp_top_v227 && dsh_temp_top_v227->used!=m->used) {
                dsh_temp_top_v227->used=m->used;
                dsh_heap_trim(m->chunk,m->used+2U);
        }
}

kword_t *
dsh_temp_alloc_v227(unsigned int words)
{
        struct dsh_temp_chunk_v227 *p=dsh_temp_top_v227;
        unsigned int at=0;
        if(!words || words>0777777U-4U) return 0;
        if(p) {
                at=p->used;
                if(at<=0777777U-4U-words &&
                    dsh_heap_grow((kword_t *)p,at+words+2U)) {
                        p->used=at+words;
                        return (kword_t *)p+2U+at;
                }
        }
        p=(struct dsh_temp_chunk_v227 *)dsh_heap_alloc(words+2U);
        if(!p) return 0;
        p->prev=dsh_temp_top_v227;
        p->used=words;
        dsh_temp_top_v227=p;
        return (kword_t *)p+2U;
}
'''
if variant=='full':
    s+='''
/* Only the last allocation in the current chunk is resizable. The
 * argv builder calls this before publishing its pointer vector. */
int
dsh_temp_grow_v227(kword_t *p,unsigned int words)
{
        struct dsh_temp_chunk_v227 *c=dsh_temp_top_v227;
        unsigned int at;
        if(!c || p<(kword_t *)c+2U ||
            p>=(kword_t *)c+2U+c->used) return 0;
        at=(unsigned int)(p-(kword_t *)c);
        if(!dsh_heap_grow((kword_t *)c,at+words)) return 0;
        c->used=at+words-2U;
        return 1;
}

void
dsh_temp_trim_v227(kword_t *p,unsigned int words)
{
        struct dsh_temp_chunk_v227 *c=dsh_temp_top_v227;
        unsigned int at=(unsigned int)(p-(kword_t *)c);
        c->used=at+words-2U;
        dsh_heap_trim((kword_t *)c,at+words);
}
'''
p.write_text(s)
p=d/'dsh_exec.c'
s=p.read_text()
# Scoped packet lifetime: restore before WAIT or another launch attempt.
a=s.index('static int\ndsh_launch_path(')
b=s.index('static int\ndsh_make_path(',a)
t=s[a:b].replace('        kword_t *block;','        kword_t *block;\n        struct dsh_temp_mark_v227 mark;')
t=t.replace('                block = dsh_heap_alloc((unsigned int)words);','                dsh_temp_mark_v227(&mark);\n                block = dsh_temp_alloc_v227((unsigned int)words);')
t=t.replace('dsh_heap_free(block);','dsh_temp_rewind_v227(&mark);')
s=s[:a]+t+s[b:]
if variant=='full':
    a=s.index('static int\ndsh_argv_store(')
    b=s.index('static int\ndsh_alias_expand(',a)
    t=s[a:b].replace('dsh_heap_grow','dsh_temp_grow_v227').replace('dsh_heap_alloc','dsh_temp_alloc_v227')
    t=t.replace('                        if (v->data != v->local)\n                                dsh_heap_free(v->data);\n','')
    s=s[:a]+t+s[b:]
    a=s.index('static int\ndsh_exec_simple_node(')
    b=s.index('static unsigned int\ndsh_job_status(',a)
    t=s[a:b].replace('        struct dsh_argv v;','        struct dsh_argv v;\n        struct dsh_temp_mark_v227 mark;')
    t=t.replace('        dsh_argv_init(&v);','        dsh_temp_mark_v227(&mark);\n        dsh_argv_init(&v);')
    t=t.replace('dsh_heap_trim(v.data, v.used);','dsh_temp_trim_v227(v.data, v.used);')
    t=t.replace('        if (v.data != v.local)\n                dsh_heap_free(v.data);','        dsh_temp_rewind_v227(&mark);')
    s=s[:a]+t+s[b:]
    # Retain native insert/erase/rebase and replace only lifetime calls.
    p2=d/'dsh_argv_pdp6_v87.s'
    t=p2.read_text().replace('dsh_heap_grow','dsh_temp_grow_v227').replace('dsh_heap_alloc','dsh_temp_alloc_v227')
    a2=t.index('av_free_v87:')
    b2=t.index('        movem   15,(10)',a2)
    t=t[:a2]+'av_free_v87:\n'+t[b2:]
    p2.write_text(t)
p.write_text(s)
p=d/'dsh_pipe_worker_v155.h'
s=p.read_text()
a=s.index('        kword_t *block;',s.index('dsh_launch_pipeline_worker('))
b=s.index('static int\ndsh_pipe_get(',a)
t=s[a:b].replace('        kword_t *block;','        kword_t *block;\n        struct dsh_temp_mark_v227 mark;')
t=t.replace('                block=dsh_heap_alloc(words);','                dsh_temp_mark_v227(&mark);\n                block=dsh_temp_alloc_v227(words);')
t=t.replace('dsh_heap_free(block);','dsh_temp_rewind_v227(&mark);')
s=s[:a]+t+s[b:]
p.write_text(s)
