/* Native packed primitive contracts, including guards and byte boundaries. */
#include "dsh.h"
#include "dsh_lex.h"

static struct { kword_t lo; struct dsh_s6 s; kword_t hi; } a,b;
static struct { kword_t lo; struct dsh_line s; kword_t hi; } line;
static struct { kword_t lo; struct dsh_token t; kword_t hi; } token;
static struct dsh_mask mask;
static kword_t packed[20];
static kword_t guard = 012345670123UL;

/* The retained C dsh_s6_put is linked in the same object. */
int u_putc(int fd,int ch) { (void)fd; (void)ch; return 0; }

int main(void)
{
        unsigned int i,j,n,k,capacity,used;
        kword_t expected;
        a.lo=a.hi=b.lo=b.hi=line.lo=line.hi=token.lo=token.hi=guard;
        for (n=0U;n<=64U;++n) {
                dsh_s6_clear(&a.s);
                for (i=0U;i<11U;++i) if(a.s.words[i]) return 1;
                if(a.s.len || a.lo!=guard || a.hi!=guard) return 2;
                for (i=0U;i<n;++i)
                        if(dsh_s6_append(&a.s,040+(int)((i+n)%64U))) return 3;
                if(a.s.len!=n || dsh_s6_get(&a.s,n)!=-1 ||
                    dsh_s6_get(&a.s,(unsigned int)-1)!=-1) return 4;
                for(i=0U;i<n;++i)
                        if(dsh_s6_get(&a.s,i)!=040+(int)((i+n)%64U)) return 5;
                for(i=0U;i<11U;++i) {
                        expected=0UL;
                        for(j=0U;j<6U;++j) {
                                k=i*6U+j;
                                if(k<n) expected|=(kword_t)((k+n)%64U)<<(30U-j*6U);
                        }
                        if(a.s.words[i]!=expected) return 6;
                }
                if(dsh_s6_copy(&b.s,&a.s) || b.s.len!=n || b.lo!=guard || b.hi!=guard) return 7;
                for(i=0U;i<11U;++i) if(b.s.words[i]!=a.s.words[i]) return 8;
                if(dsh_s6_copy(&b.s,&b.s)) return 9;
                used=1U+(n+5U)/6U;
                for(capacity=0U;capacity<=18U;++capacity) {
                        for(i=0U;i<20U;++i) packed[i]=guard;
                        if(capacity<used) {
                                if(dsh_s6_pack(&a.s,packed+1,capacity)!=-1) return 10;
                                for(i=0U;i<20U;++i) if(packed[i]!=guard) return 11;
                                continue;
                        }
                        if(dsh_s6_pack(&a.s,packed+1,capacity) || packed[1]!=n ||
                            packed[0]!=guard || packed[capacity+1]!=guard) return 12;
                        for(i=1U;i<capacity;++i)
                                if(packed[i+1]!=(i<used?a.s.words[i-1]:0UL)) return 13;
                        packed[1]|=0123456000000UL;
                        if(dsh_s6_from_counted(&b.s,packed+1) || b.s.len!=n ||
                            b.lo!=guard || b.hi!=guard) return 14;
                        for(i=0U;i<11U;++i) if(b.s.words[i]!=a.s.words[i]) return 15;
                }
        }
        if(dsh_s6_append(&a.s,'A')!=-1 || a.s.len!=64U ||
            dsh_s6_append(0,'A')!=-1 || dsh_s6_get(0,0)!=-1 ||
            dsh_s6_copy(0,&a.s)!=-1 || dsh_s6_copy(&a.s,0)!=-1 ||
            dsh_s6_pack(0,packed,20U)!=-1 || dsh_s6_pack(&a.s,0,20U)!=-1 ||
            dsh_s6_from_counted(0,packed)!=-1 || dsh_s6_from_counted(&b.s,0)!=-1) return 16;
        packed[0]=65U;
        if(dsh_s6_from_counted(&b.s,packed)!=-1 || b.s.len!=64U) return 17;
        dsh_s6_clear(&a.s);
        if(dsh_s6_append(&a.s,037)!=-1 || dsh_s6_append(&a.s,0140)!=-1 ||
            dsh_s6_append(&a.s,-1)!=-1 || a.s.len) return 18;
        for(i=0U;i<30U;++i) line.s.words[i]=guard;
        dsh_line_clear(&line.s); dsh_line_clear(0);
        if(line.s.len || line.lo!=guard || line.hi!=guard) return 19;
        for(i=0U;i<30U;++i) if(line.s.words[i]) return 20;
        line.s.len=180U;
        for(i=0U;i<180U;++i) line.s.words[i/6U]|=(kword_t)(i%64U)<<(30U-(i%6U)*6U);
        for(i=0U;i<180U;++i) if(dsh_line_get(&line.s,i)!=040+(int)(i%64U)) return 21;
        if(dsh_line_get(&line.s,180U) || dsh_line_get(0,0) ||
            dsh_line_get(&line.s,(unsigned int)-1)) return 22;
        token.t.type=DSH_T_WORD; token.t.text.len=64U;
        for(i=0U;i<11U;++i) token.t.text.words[i]=guard;
        token.t.literal_mask.bits[0]=token.t.literal_mask.bits[1]=guard;
        token.t.quote_mask.bits[0]=token.t.quote_mask.bits[1]=guard;
        dsh_token_clear(&token.t); dsh_token_clear(0);
        if(token.t.type || token.t.text.len || token.lo!=guard || token.hi!=guard ||
            token.t.literal_mask.bits[0] || token.t.literal_mask.bits[1] ||
            token.t.quote_mask.bits[0] || token.t.quote_mask.bits[1]) return 23;
        for(i=0U;i<11U;++i) if(token.t.text.words[i]) return 24;
        for(i=0U;i<64U;++i) {
                dsh_mask_clear(&mask);
                mask.bits[0]=DSH_MASK_EMPTY_QUOTE;
                dsh_mask_set(&mask,i);
                for(j=0U;j<64U;++j) if(dsh_mask_test(&mask,j)!=(i==j)) return 25;
                if(!(mask.bits[0]&DSH_MASK_EMPTY_QUOTE)) return 26;
                dsh_mask_set(&mask,64U); dsh_mask_set(&mask,(unsigned int)-1);
                if(dsh_mask_test(&mask,64U) || dsh_mask_test(&mask,(unsigned int)-1) || dsh_mask_test(0,0)) return 27;
        }
        dsh_s6_clear(&a.s);
        if(!dsh_s6_eq_text(&a.s,"") || dsh_s6_eq_text(&a.s,"X")) return 28;
        dsh_s6_append(&a.s,'A'); dsh_s6_append(&a.s,'B'); dsh_s6_append(&a.s,'C');
        dsh_s6_append(&a.s,'D'); dsh_s6_append(&a.s,'E'); dsh_s6_append(&a.s,'F');
        if(!dsh_s6_eq_text(&a.s,"aBcDeF") || dsh_s6_eq_text(&a.s,"ABCDEF ") ||
            dsh_s6_eq_text(&a.s,"ABCDE") || dsh_s6_eq_text(&a.s,"ABCXEF") ||
            dsh_s6_eq_text(0,"ABCDEF") || dsh_s6_eq_text(&a.s,0)) return 29;
        return 0;
}
