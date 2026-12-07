#include "daimos-dsh-postfix-20261207-v62.h"

struct writer {
        const struct dsh_node *nodes;
        kword_t *body;
        unsigned int used,cap,pos,seen,count;
};

static int put(struct writer *w,const kword_t *record)
{
        unsigned int n=dsh_record_words(record);
        if(n>w->cap-w->pos)
                return -1;
        (void)dsh_record_copy(record,w->body+w->pos);
        w->pos+=n;
        return 0;
}

static int lower(struct writer *w,unsigned int idx)
{
        const struct dsh_node *n;
        unsigned int i,flags,start,count,type;
        if(idx>=w->used || (w->seen&(1U<<idx)))
                return -1;
        w->seen|=1U<<idx;
        start=w->pos;count=w->count++;
        n=w->nodes+idx;type=(unsigned int)n->type;flags=0U;
        for(i=0U;i<n->argc;++i)
                if(put(w,n->args[i]))
                        return -1;
        if(type==DSH_N_SIMPLE) {
                flags=n->child[DSH_NODE_FLAGS];
                flags=(flags&017U)|(DSH_SUBST_INDEX(flags)<<4U);
                for(i=0U;i<2U;++i)
                        if(n->redir[i] && put(w,n->redir[i]))
                                return -1;
        } else {
                if((type==DSH_N_IF && n->child[2]!=DSH_NONE) ||
                    (type==DSH_N_CASE_ARM && n->child[1]!=DSH_NONE))
                        flags=1U;
                for(i=0U;i<(type==DSH_N_IF?3U:2U);++i)
                        if(n->child[i]!=DSH_NONE && lower(w,n->child[i]))
                                return -1;
        }
        if(w->pos>=w->cap)
                return -1;
        w->body[w->pos]=(kword_t)type|
            ((kword_t)(w->pos-start+1U)<<5U)|
            ((kword_t)(w->count-count)<<15U)|
            ((kword_t)n->argc<<20U)|((kword_t)flags<<25U);
        ++w->pos;
        return 0;
}

int
pf62_encode(const struct dsh_node *nodes,unsigned int used,
    unsigned int root,kword_t *body,unsigned int cap)
{
        struct writer w;
        if(!nodes || !body || !used || used>DSH_PARSE_MAX_NODES ||
            !cap || cap>PF62_MAX_WORDS)
                return -1;
        w.nodes=nodes;w.body=body;w.used=used;w.cap=cap;
        w.pos=w.seen=w.count=0U;
        return lower(&w,root)?-1:(int)w.pos;
}
