#!/usr/bin/env python3
"""Private V224 final-vector experiment, with bounded lazy compaction."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('#define DSH_ARGV_LOCAL_WORDS')
b=s.index('static int\ndsh_has_wild(',a)
s=s[:a]+'''#define DSH_ARGV_LOCAL_WORDS 24U
#define DSH_ARGV_UNUSED_V225 ((kword_t)-1)
struct dsh_argv {
        kword_t *data;
        int used,capacity,argc,first,dirty;
        union {
                kword_t offset[DSH_MAX_ARGS];
                kword_t *index[DSH_MAX_ARGS];
        } slots;
        kword_t local[DSH_ARGV_LOCAL_WORDS];
};

/* Final arguments grow from the front of the index; pending arguments
 * occupy its tail. Offsets survive relocation without pointer rebasing.
 * Empty slots during alias expansion are not records. */
static void
dsh_argv_init(struct dsh_argv *v)
{
        int i;
        v->data=v->local;
        v->used=v->argc=v->dirty=0;
        v->first=DSH_MAX_ARGS;
        v->capacity=DSH_ARGV_LOCAL_WORDS;
        for(i=0;i<(int)DSH_MAX_ARGS;++i)
                v->slots.offset[i]=DSH_ARGV_UNUSED_V225;
}

/* Compact only when garbage would otherwise force growth, or once at
 * publication. Never retain dead records in an executing command.
 * Keep physical order, and update the logical offsets independently. */
static void
dsh_argv_compact_v225(struct dsh_argv *v)
{
        int r,w,i,n,j;
        if(!v->dirty) return;
        w=0;
        for(r=0;r<v->used;r+=n) {
                n=1+((int)v->data[r]+5)/6;
                for(i=0;i<(int)DSH_MAX_ARGS;++i) {
                        if(i==v->argc && i<v->first) i=v->first;
                        if(i==(int)DSH_MAX_ARGS) break;
                        if(v->slots.offset[i]!=(kword_t)r) continue;
                        v->slots.offset[i]=(kword_t)w;
                        if(r!=w)
                                for(j=0;j<n;++j) v->data[w+j]=v->data[r+j];
                        w+=n;
                        break;
                }
        }
        v->used=w;
        v->dirty=0;
}

static int
dsh_argv_store_v225(struct dsh_argv *v,int slot,const struct dsh_s6 *word)
{
        int n=1+((int)word->len+5)/6,need,i;
        kword_t *p;
        if(v->used+n>v->capacity) dsh_argv_compact_v225(v);
        need=v->used+n;
        if(need>v->capacity) {
                need=(need+15)&~15;
                if(v->data==v->local || !dsh_heap_grow(v->data,need)) {
                        p=dsh_heap_alloc(need);
                        if(!p) return -1;
                        for(i=0;i<v->used;++i) p[i]=v->data[i];
                        if(v->data!=v->local) dsh_heap_free(v->data);
                        v->data=p;
                }
                v->capacity=need;
        }
        if(dsh_s6_pack(word,v->data+v->used,n)) return -1;
        v->slots.offset[slot]=(kword_t)v->used;
        v->used+=n;
        return 0;
}

static int
dsh_argv_append_v225(struct dsh_argv *v,const struct dsh_s6 *word)
{
        if(v->argc>=v->first) return -1;
        if(dsh_argv_store_v225(v,v->argc,word)) return -1;
        ++v->argc;
        return 0;
}

static int
dsh_alias_expand(struct dsh_state *st,struct dsh_argv *v,
    struct dsh_mask *quote_masks)
{
        const kword_t *value;
        struct dsh_s6 word;
        unsigned int i,p,first,replc,in_word;
        int slot;
        if(v->first==(int)DSH_MAX_ARGS) return 0;
        (void)dsh_s6_from_counted(&word,v->data+v->slots.offset[v->first]);
        if(dsh_s6_eq_text(&word,"ALIAS")) return 0;
        i=dsh_alias_find(st,&word);
        if(i==DSH_MAX_ALIASES) return 0;
        value=dsh_alias_value_v200(st->aliases[i]);
        replc=in_word=0;
        for(p=0;p<(unsigned int)value[0];++p) {
                if(dsh_record_get(value,p)==' ') in_word=0;
                else if(!in_word) {++replc;in_word=1;}
        }
        if(!replc || replc>(unsigned int)(v->first+1)) return -1;
        v->slots.offset[v->first++]=DSH_ARGV_UNUSED_V225;
        v->dirty=1;
        v->first-=(int)replc;
        slot=v->first;
        p=0;
        while(p<(unsigned int)value[0]) {
                while(p<(unsigned int)value[0] && dsh_record_get(value,p)==' ') ++p;
                first=p;
                while(p<(unsigned int)value[0] && dsh_record_get(value,p)!=' ') ++p;
                if(first==p) break;
                if(dsh_copy_range_v200(&word,value+1U,first,p) ||
                    dsh_argv_store_v225(v,slot,&word)) return -1;
                dsh_mask_clear(&quote_masks[slot++]);
        }
        return 0;
}

'''+s[b:]
s=s.replace('struct dsh_argv *out, unsigned int *countp)','struct dsh_argv *out)',1)
s=s.replace('dsh_argv_insert(out, *countp, prefix)','dsh_argv_append_v225(out,prefix)',1)
s=s.replace('                ++*countp;\n','',1).replace('                    out, countp) != 0)','                    out) != 0)',1)
a=s.index('static int\ndsh_glob_argv(')
b=s.index('/* -1 means unchanged',a)
s=s[:a]+'''static int
dsh_glob_argv(struct dsh_argv *v,const struct dsh_mask *quote_masks)
{
        struct dsh_s6 pattern,prefix;
        int i,j,matches;
        kword_t offset;
        while(v->first<(int)DSH_MAX_ARGS) {
                i=v->first++;
                offset=v->slots.offset[i];
                v->slots.offset[i]=DSH_ARGV_UNUSED_V225;
                (void)dsh_s6_from_counted(&pattern,v->data+offset);
                if(!dsh_has_wild(&pattern,&quote_masks[i])) {
                        v->slots.offset[v->argc++]=offset;
                        continue;
                }
                v->dirty=1;
                dsh_s6_clear(&prefix);
                j=0;
                if(pattern.len && dsh_s6_get(&pattern,0)=='/') {
                        if(dsh_s6_append(&prefix,'/')) return -1;
                        j=1;
                }
                matches=v->argc;
                if(dsh_glob_walk(&pattern,&quote_masks[i],j,&prefix,0,v))
                        return -1;
                if(v->argc==matches && dsh_argv_append_v225(v,&pattern))
                        return -1;
        }
        dsh_argv_compact_v225(v);
        /* Publish only now; reverse conversion also permits hosted
         * builds in which pointers occupy more space than offsets. */
        for(i=v->argc-1;i>=0;--i)
                v->slots.index[i]=v->data+v->slots.offset[i];
        return 0;
}

'''+s[b:]
s=s.replace('        unsigned int i, argc=PF62_ARGC(*n), flags=PF62_SIMPLE_FLAGS(*n);','        unsigned int i,slot,argc=PF62_ARGC(*n), flags=PF62_SIMPLE_FLAGS(*n);',1)
a=s.index('static int\ndsh_expand_node_argv(')
b=s.index('static int\ndsh_exec_assignment(',a)
t=s[a:b].replace('        for (i = 0U; i < argc; ++i) {','        v->first=(int)(DSH_MAX_ARGS-argc);\n        for (i=0U; i<argc; ++i) {\n                slot=(unsigned int)v->first+i;',1).replace('&quote_masks[i]','&quote_masks[slot]').replace('dsh_argv_insert(v, v->argc, &word)','dsh_argv_store_v225(v,(int)slot,&word)')
s=s[:a]+t+s[b:]
s=s.replace('v.argc, v.index,','v.argc, v.slots.index,',1)
p.write_text(s)
p=dst/'userland/Makefile'
s=p.read_text().replace(' dsh/dsh_argv_pdp6_v87.s','').replace(' -DDSH_NATIVE_ARGV_V204','')
p.write_text(s)
