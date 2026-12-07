/* Native-size experiment for a self-delimiting postfix tree.
 * No interpreter or kernel changes. Only validated/trusted roots
 * may use the constant-space child accessor. */
#include "daimos-dsh-postfix-20261207-v62.h"
#include "dsh_lex.h"

/* Child count in low two bits, requires arguments in bit 2,
 * exactly one argument in bit 3, valid in bit 4. */
static const unsigned int shape[] = {
        16,20,18,18,18,18,17,19,21,18,18,17,0,29,29,22,17
};

static unsigned int
children(kword_t h)
{
        unsigned int type=PF62_TYPE(h);
        unsigned int n=shape[type]&3U;
        if ((type==DSH_N_IF || type==DSH_N_CASE_ARM) &&
            !(PF62_FLAGS(h)&1U))
                --n;
        return n;
}

const kword_t *
pf62_child(const kword_t *root,unsigned int slot)
{
        unsigned int n=children(*root);
        if(slot>=n)
                return 0;
        --root;
        while(--n>slot)
                root-=PF62_SPAN(*root);
        return root;
}

/* Return zero only after verifying the claimed span, node count,
 * contextual arm type, all operand extents, and exact partition.
 * Each recursive call is to a strictly smaller, disjoint interval.
 * A decreasing shared budget also bounds depth before recursion.
 */
static int
check(const kword_t *body,unsigned int words,unsigned int arm,
    unsigned int *budget,unsigned int *records)
{
        kword_t h;
        unsigned int type,argc,flags,n,layout,left,len,i,count;
        const kword_t *r;

        if(!words || !*budget)
                return -1;
        --*budget;
        count=*budget;
        h=body[words-1U];
        type=PF62_TYPE(h);argc=PF62_ARGC(h);flags=PF62_FLAGS(h);
        if(type>=sizeof(shape)/sizeof(shape[0]) ||
            !(layout=shape[type]) || h>>34U ||
            PF62_SPAN(h)!=words || argc>DSH_MAX_ARGS ||
            ((type==DSH_N_CASE_ARM)!=(arm!=0U)) ||
            ((layout&4U)? !argc : argc!=0U) ||
            ((layout&8U) && argc!=1U))
                return -1;
        if(type==DSH_N_SIMPLE) {
                if(((flags&DSH_REDIR_APPEND)&&!(flags&DSH_REDIR_OUT)) ||
                    ((flags&DSH_SUBST_ARG)?
                     (flags>>4U)>=argc : (flags>>4U)!=0U))
                        return -1;
                argc+=(flags&DSH_REDIR_IN)!=0U;
                argc+=(flags&DSH_REDIR_OUT)!=0U;
        } else if(flags>((type==DSH_N_IF || type==DSH_N_CASE_ARM)?1U:0U))
                return -1;
        left=words-1U;
        n=children(h);
        while(n) {
                --n;
                if(!left)
                        return -1;
                len=PF62_SPAN(body[left-1U]);
                if(!len || len>left)
                        return -1;
                left-=len;
                if(check(body+left,len,type==DSH_N_CASE ||
                    (type==DSH_N_CASE_ARM && n==1U),budget,records))
                        return -1;
        }
        if(PF62_COUNT(h)!=count-*budget+1U)
                return -1;
        r=body;
        for(i=0U;i<argc;++i) {
                if(!left || !*records)
                        return -1;
                --*records;
                if(DSH_RECORD_LEN(r)>DSH_S6_MAX_CHARS ||
                    DSH_RECORD_TYPE(r)!=DSH_T_WORD ||
                    (r[0]>>DSH_RECORD_MASK_SHIFT)>017UL)
                        return -1;
                if(type==DSH_N_SIMPLE && (flags&DSH_SUBST_ARG) &&
                    i==(flags>>4U) &&
                    (DSH_RECORD_QUOTED(r) ||
                     (r[0]>>DSH_RECORD_MASK_SHIFT)!=0UL))
                        return -1;
                len=dsh_record_words(r);
                if(len>left)
                        return -1;
                left-=len;
                r+=len;
        }
        return left? -1:0;
}

int
pf62_validate(const kword_t *body,unsigned int words)
{
        unsigned int budget=DSH_PARSE_MAX_NODES, records=DSH_SCRIPT_MAX_TOKENS;
        if(!body || !words || words>PF62_MAX_WORDS)
                return -1;
        return check(body,words,0U,&budget,&records);
}
