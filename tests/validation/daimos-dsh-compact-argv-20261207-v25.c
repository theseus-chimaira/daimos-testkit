/* Exact compact counted argv, including unchanged dense input and guards. */
#include "dsh.h"

/* Historical primitive retained in the testkit after v26 replaced it. */
kword_t **dsh_s6_compact_argv_v25(struct dsh_s6 *, unsigned int);

static struct { kword_t lo; struct dsh_s6 args[DSH_MAX_ARGS]; kword_t hi; } data;
static struct dsh_s6 original[DSH_MAX_ARGS], restored;
static const kword_t guard=012345670123UL;
int u_putc(int fd,int ch) { (void)fd; (void)ch; return 0; }

static int same(const struct dsh_s6 *a,const struct dsh_s6 *b)
{
        unsigned int i;
        if(a->len!=b->len) return 0;
        for(i=0U;i<DSH_S6_MAX_WORDS;++i)
                if(a->words[i]!=b->words[i]) return 0;
        return 1;
}
int main(void)
{
        unsigned int count,n,i,j,len,words,stride;
        kword_t **index,*next;
        stride=sizeof(struct dsh_s6)/sizeof(kword_t);
        data.lo=data.hi=guard;
        for(count=1U;count<=DSH_MAX_ARGS;++count) {
                for(n=0U;n<=DSH_S6_MAX_CHARS;++n) {
#ifdef DSH_TEST_AAP_BOUNDARIES
                        /* AAP instruction-step mode is much slower. Keep
                         * every argument count and key length boundaries. */
                        if(n!=0U && n!=1U && n!=5U && n!=6U && n!=7U &&
                            n!=31U && n!=32U && n!=63U && n!=64U) continue;
#endif
                        words=0U;
                        for(i=0U;i<DSH_MAX_ARGS;++i) {
                                len=(n+i*13U)%65U;
                                if(n==64U) len=64U;
                                dsh_s6_clear(&original[i]);
                                for(j=0U;j<len;++j)
                                        if(dsh_s6_append(&original[i],040+(int)((i+j)%64U))) return 1;
                                if(dsh_s6_copy(&data.args[i],&original[i])) return 2;
                                if(i<count) words+=1U+(len+5U)/6U;
                        }
                        index=dsh_s6_compact_argv_v25(data.args,count);
                        if(words+count+2U>=count*stride) {
                                if(index) return 3;
                                for(i=0U;i<DSH_MAX_ARGS;++i) if(!same(&data.args[i],&original[i])) return 4;
                        } else {
                                next=(kword_t *)data.args;
                                if(!index || (kword_t *)index!=next+words) return 5;
                                for(i=0U;i<count;++i) {
                                        if(index[i]!=next || dsh_s6_from_counted(&restored,index[i]) ||
                                            !same(&restored,&original[i])) return 6;
                                        next+=1U+(original[i].len+5U)/6U;
                                }
                                for(i=count;i<DSH_MAX_ARGS;++i) if(!same(&data.args[i],&original[i])) return 7;
                        }
                        if(data.lo!=guard || data.hi!=guard) return 8;
                }
        }
        data.args[0].len=65U;
        if(dsh_s6_compact_argv_v25(data.args,1U) || data.args[0].len!=65U ||
            dsh_s6_compact_argv_v25(data.args,0U) ||
            dsh_s6_compact_argv_v25(data.args,DSH_MAX_ARGS+1U) ||
            dsh_s6_compact_argv_v25(0,1U)) return 9;
        return 0;
}
