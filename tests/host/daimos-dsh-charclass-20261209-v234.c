/* Compare packed expansion to the frozen V52 fixed-token evaluator.
 * Check exact results, partial failure prefixes and quote bits. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include "dsh_lex.h"

extern int old_expand_record(struct dsh_state *,const kword_t *,
    struct dsh_s6 *,struct dsh_mask *);
extern int old_lex_next(const struct dsh_line *,unsigned int *,kword_t *);

static struct dsh_state state;
static struct dsh_s6 arg[3], values[3];
static kword_t args[3][12], *counted[3];
static unsigned long cases;

const kword_t *dsh_var_view_v209(const struct dsh_state *st,
    const struct dsh_s6 *name,unsigned int *len)
{
        unsigned int i;
        static const char *names[]={"A","NAME","FULL"};
        (void)st;
        for(i=0;i<3U;++i)
                if(dsh_s6_eq_text(name,names[i])) {
                        *len=values[i].len;
                        return values[i].words;
                }
        *len=0;
        return 0;
}
int dsys_getpid(void) { return 12; }
int dsys_getcwd(kword_t *p, unsigned int n) { (void)p; (void)n; return -1; }

static void make(struct dsh_s6 *s,const char *t)
{
        dsh_s6_clear(s);
        while(*t) if(dsh_s6_append(s,*t++)) abort();
}
static uint32_t seed=UINT32_C(0x53d5a5);
static unsigned int next(unsigned int n)
{
        seed=seed*UINT32_C(1664525)+UINT32_C(1013904223);
        return (unsigned int)((seed>>8)%n);
}
static void compare(const struct dsh_token *t)
{
        kword_t record[18], saved[18];
        struct dsh_s6 a,b;
        struct dsh_mask qa,qb;
        unsigned int mode,i;
        int ra,rb;

        for(i=0U;i<18U;++i) record[i]=012345670123UL;
        (void)dsh_record_pack(t,record+1);
        memcpy(saved,record,sizeof(record));
        for(mode=0U;mode<2U;++mode) {
                state.counted_args=counted;
                ra=old_expand_record(&state,record+1,&a,(mode&1U)?&qa:0);
                rb=dsh_expand_record(&state,record+1,&b,(mode&1U)?&qb:0);
                ++cases;
                if(ra!=rb || a.len!=b.len ||
                    memcmp(a.words,b.words,sizeof(a.words)) ||
                    ((mode&1U) && memcmp(qa.bits,qb.bits,sizeof(qa.bits))) ||
                    memcmp(record,saved,sizeof(record))) {
                        fprintf(stderr,"FAIL record expansion case %lu, mode %u, len %u\n",
                            cases,mode,t->text.len);
                        exit(1);
                }
        }
}
/* Compare the complete token stream, including exact record extents,
 * masks, error status and consumed input position. */
static unsigned long lex_cases;
static void lex_compare(const char *p,unsigned int n)
{
        struct dsh_line l;
        kword_t a[16],b[16];
        unsigned int i,x=0,y=0;
        int ra,rb;
        dsh_line_clear(&l);
        l.len=n;
        for(i=0;i<n;++i)
                l.words[i/6U]|=(kword_t)(p[i]-32)<<(30U-6U*(i%6U));
        do {
                memset(a,0,sizeof(a));memset(b,0,sizeof(b));
                ra=old_lex_next(&l,&x,a);
                rb=dsh_lex_next_v216(&l,&y,b);
                if(ra!=rb || x!=y ||
                    (ra>0 && memcmp(a,b,(size_t)ra*sizeof(kword_t))))
                        abort();
        } while(ra>0);
        ++lex_cases;
}
int main(void)
{
        static const char *tests[]={"","A","$","$?","$$","$#","$0","$1",
            "$2","$3","$9","$@","$A","$NAME","$FULL","$[NAME]","$[]",
            "$[NAME","$[1A]","$[A-B]","$[A]TAIL","A$FULL","$FULL$A",
            "$[MISSING]","$!","A$@B","$A$?$$","$[FULL]","$[NAME]$2"};
        static const char *parts[]={"A","$A","$NAME","$FULL","$[NAME]",
            "$1","$@","$$","$?","$#","$[","$[]","$[A]","$[1A]","!"," "};
        struct dsh_token t;
        char buf[65];
        unsigned int i,j,k,n,m,flags;
        make(&state.identity,"DSH");
        state.arg0=&state.identity;
        state.argc=3U;
        state.status=127U;
        make(&arg[0],"A B");
        make(&arg[1],"");
        make(&arg[2],"*?");
        make(&values[0],"X*");
        make(&values[1],"VALUE");
        memset(buf,'Z',64U);buf[64]=0;
        make(&values[2],buf);
        for(i=0U;i<3U;++i) {
                if(dsh_s6_pack(&arg[i],args[i],12U)) return 1;
                counted[i]=args[i];
        }
        for(i=0U;i<sizeof(tests)/sizeof(tests[0]);++i)
                for(flags=0U;flags<16U;++flags) {
                        dsh_token_clear(&t);t.type=DSH_T_WORD;
                        make(&t.text,tests[i]);
                        for(j=0U;j<2U;++j) {
                                if(flags&(1U<<j))t.literal_mask.bits[j]=037777777777UL;
                                if(flags&(4U<<j))t.quote_mask.bits[j]=037777777777UL;
                        }
                        t.quote_mask.bits[0]|=DSH_MASK_EMPTY_QUOTE;
                        compare(&t);
                }
        for(i=0U;i<=64U;++i)
                for(flags=0U;flags<16U;++flags) {
                        dsh_token_clear(&t);t.type=DSH_T_WORD;
                        for(j=0U;j<i;++j) if(dsh_s6_append(&t.text,040+(int)(j&077U))) return 2;
                        for(j=0U;j<2U;++j) {
                                if(flags&(1U<<j))t.literal_mask.bits[j]=037777777777UL;
                                if(flags&(4U<<j))t.quote_mask.bits[j]=037777777777UL;
                        }
                        compare(&t);
                }
        for(i=0U;i<30000U;++i) {
                dsh_token_clear(&t);t.type=DSH_T_WORD;
                n=0U;m=next(24U);
                for(j=0U;j<m;++j) {
                        const char *part=parts[next(sizeof(parts)/sizeof(parts[0]))];
                        k=(unsigned int)strlen(part);
                        if(n+k>64U)break;
                        memcpy(buf+n,part,k);n+=k;
                }
                buf[n]=0;make(&t.text,buf);
                for(j=0U;j<n;++j) {
                        if(next(4U)==0U)dsh_mask_set(&t.literal_mask,j);
                        if(next(4U)==0U)dsh_mask_set(&t.quote_mask,j);
                }
                if(next(2U))t.quote_mask.bits[0]|=DSH_MASK_EMPTY_QUOTE;
                compare(&t);
        }
        /* Exhaust all triples of the SIXBIT alphabet. Also test the
         * four-character redirection operators and longer fragments. */
        for(i=0;i<64U;++i)
            for(j=0;j<64U;++j)
                for(k=0;k<64U;++k) {
                        buf[0]=(char)(32+i);buf[1]=(char)(32+j);
                        buf[2]=(char)(32+k);lex_compare(buf,3U);
                }
        lex_compare("1>&2",4U);lex_compare("2>&1",4U);
        for(i=0;i<4000U;++i) {
                n=next(65U);
                for(j=0;j<n;++j)buf[j]=(char)(32+next(64U));
                lex_compare(buf,n);
        }
        printf("PASS V234 expansion %lu; lexer %lu cases\n",cases,lex_cases);
        return 0;
}

/* New write/diagnostic paths are not part of this read-only fixture. */
int dsh_assign_var(struct dsh_state *st, const struct dsh_s6 *name, const struct dsh_s6 *value, int exported)
{ (void)st; (void)name; (void)value; (void)exported; abort(); }
int u_putc(int fd, int ch) { (void)fd; (void)ch; abort(); }
int u_puts(int fd, const char *s) { (void)fd; (void)s; abort(); }
int u_crlf(int fd) { (void)fd; abort(); }
