/* Compare actual V79/V80 packed expansion, including partial overflow.
 * Host formatter reference is independent of native code. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include "dsh_lex.h"

extern int old_expand_record(const struct dsh_state *, const kword_t *,
    struct dsh_s6 *, struct dsh_mask *);
void u_uint_s6(kword_t *dst,kword_t value)
{
        struct dsh_s6 s;
        char digits[12];
        unsigned int i=0;
        dsh_s6_clear(&s);
        do {digits[i++]=(char)('0'+value%10UL);value/=10UL;}while(value);
        while(i)if(dsh_s6_append(&s,digits[--i]))abort();
        if(dsh_s6_pack(&s,dst,3U))abort();
}

static struct dsh_state state;
static struct dsh_s6 arg[3], values[3];
static kword_t args[3][12], *counted[3];
static unsigned long cases;

const struct dsh_s6 *dsh_var_get(const struct dsh_state *st,
    const struct dsh_s6 *name)
{
        (void)st;
        if(dsh_s6_eq_text(name,"A")) return &values[0];
        if(dsh_s6_eq_text(name,"NAME")) return &values[1];
        if(dsh_s6_eq_text(name,"FULL")) return &values[2];
        return 0;
}
int dsys_getpid(void) { return 12; }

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
        for(mode=0U;mode<4U;++mode) {
                state.args=(mode&1U)?arg:0;
                state.counted_args=(mode&1U)?0:counted;
                ra=old_expand_record(&state,record+1,&a,(mode&2U)?&qa:0);
                rb=dsh_expand_record(&state,record+1,&b,(mode&2U)?&qb:0);
                ++cases;
                if(ra!=rb || a.len!=b.len ||
                    memcmp(a.words,b.words,sizeof(a.words)) ||
                    ((mode&2U) && memcmp(qa.bits,qb.bits,sizeof(qa.bits))) ||
                    memcmp(record,saved,sizeof(record))) {
                        fprintf(stderr,"FAIL record expansion case %lu, mode %u, len %u\n",
                            cases,mode,t->text.len);
                        exit(1);
                }
        }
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
        /* Full unsigned target-width status, and every remaining output
         * capacity. Host unsigned int is 32 bits; native format fixture
         * separately covers all 36 bits. */
        for(i=0U;i<=62U;++i) {
                dsh_token_clear(&t);t.type=DSH_T_WORD;
                for(j=0;j<i;++j)dsh_s6_append(&t.text,'A');
                dsh_s6_append(&t.text,'$');dsh_s6_append(&t.text,'?');
                dsh_mask_set(&t.quote_mask,i);
                for(j=0;j<32U;++j) {
                        state.status=(1U<<j);compare(&t);
                        state.status=(1U<<j)-1U;compare(&t);
                }
                state.status=~0U;compare(&t);
        }
        printf("PASS V79/V80 exact expansion: %lu cases\n",cases);
        return 0;
}
