/* All text lengths and sparse mask combinations, exact native storage. */
#include "dsh_lex.h"
static struct dsh_token in;
static struct dsh_s6 out;
static struct { kword_t before; struct dsh_mask masks[2]; kword_t after; } decoded;
static kword_t data[18], copy[19];
static const kword_t guard=012345670123UL;
int u_putc(int fd,int ch) { (void)fd; (void)ch; return 0; }
int main(void)
{
        unsigned int len,flags,i,n,w;
        kword_t lanes[4];
        lanes[0]=020000000001UL; lanes[1]=020000000000UL;
        lanes[2]=DSH_MASK_EMPTY_QUOTE; lanes[3]=037777777777UL;
        for(len=0U;len<=64U;++len) {
                for(flags=0U;flags<16U;++flags) {
                        dsh_token_clear(&in);
                        in.type=DSH_T_WORD | (flags?DSH_T_QUOTED:0);
                        for(i=0U;i<len;++i)
                                if(dsh_s6_append(&in.text,040+(int)((i+len)%64U))) return 1;
                        w=1U+(len+5U)/6U;
                        for(i=0U;i<4U;++i) {
                                kword_t v=(flags&(1U<<i))?lanes[i]:0UL;
                                if(i<2U) in.literal_mask.bits[i]=v;
                                else in.quote_mask.bits[i-2U]=v;
                                if(v) ++w;
                        }
                        for(i=0U;i<18U;++i) data[i]=guard;
                        n=dsh_record_pack(&in,data+1);
                        if(n!=w || dsh_record_pack(&in,0)!=w ||
                            dsh_record_words(data+1)!=w || data[0]!=guard ||
                            data[n+1]!=guard || DSH_RECORD_LEN(data+1)!=len) return 2;
                        for(i=0U;i<19U;++i) copy[i]=guard;
                        if(dsh_record_copy(data+1,0)!=n ||
                            dsh_record_copy(data+1,copy+2)!=n ||
                            copy[1]!=guard || copy[n+2]!=guard) return 7;
                        for(i=0U;i<n;++i) if(copy[i+2]!=data[i+1]) return 8;
                        if(dsh_record_copy(copy+2,copy+1)!=n || copy[0]!=guard) return 9;
                        for(i=0U;i<n;++i) if(copy[i+1]!=data[i+1]) return 10;
                        if(dsh_record_copy(copy+1,copy+1)!=n) return 11;
                        decoded.before=decoded.after=guard;
                        for(i=0U;i<2U;++i)
                                decoded.masks[0].bits[i]=decoded.masks[1].bits[i]=guard;
                        dsh_record_masks(data+1,decoded.masks);
                        if(decoded.before!=guard || decoded.after!=guard ||
                            data[0]!=guard || data[n+1]!=guard) return 12;
                        if(dsh_s6_from_counted(&out,data+1) ||
                            in.type!=(int)((data[1]>>DSH_RECORD_TYPE_SHIFT)&037UL) ||
                            in.text.len!=out.len) return 3;
                        for(i=0U;i<11U;++i) if(in.text.words[i]!=out.words[i]) return 4;
                        for(i=0U;i<2U;++i) if(in.literal_mask.bits[i]!=decoded.masks[0].bits[i] ||
                            in.quote_mask.bits[i]!=decoded.masks[1].bits[i]) return 5;
                }
        }
        dsh_token_clear(&in); in.type=DSH_T_PIPE;
        if(dsh_record_pack(&in,data)!=1U || DSH_RECORD_TYPE(data)!=DSH_T_PIPE || dsh_record_kw(data)) return 6;
        return 0;
}
