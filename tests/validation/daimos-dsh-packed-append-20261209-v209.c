/* Native byte-pointer append versus the existing character primitives.
 * All destination alignments, lengths, source lengths and truncations.
 * Dirty source padding, metadata, source preservation and guard words. */
#include "dsh.h"

kword_t __test_exit;
static struct {
        kword_t before;
        struct dsh_s6 word;
        kword_t after;
} dest;
static struct dsh_s6 fixed, expect;
static kword_t record[DSH_S6_MAX_WORDS+3U], saved[DSH_S6_MAX_WORDS+3U];

static int same(void)
{
        unsigned int i;
        if (dest.before != 012345UL || dest.after != 076543UL ||
            dest.word.len != expect.len)
                return 0;
        for (i=0U; i<DSH_S6_MAX_WORDS; ++i)
                if (dest.word.words[i] != expect.words[i])
                        return 0;
        for (i=0U; i<DSH_S6_MAX_WORDS+3U; ++i)
                if (record[i] != saved[i])
                        return 0;
        return 1;
}

int main(void)
{
        unsigned int d,n,i,used,shift;
        int want, rc;
        kword_t bits;

        dest.before=012345UL;
        dest.after=076543UL;
        for (n=0U; n<=66U; ++n) {
                dsh_s6_clear(&fixed);
                /* Construct 66-character sources without relying on a
                 * fixed buffer append beyond its public 64-char limit. */
                fixed.len=n;
                for (i=0U;i<n;++i)
                        fixed.words[i/6U] |= (kword_t)((i*13U+n)&077U)
                            << (30U-6U*(i%6U));
                used=(n+5U)/6U;
                if (n%6U) {
                        shift=36U-6U*(n%6U);
                        fixed.words[used-1U] |= (1UL<<shift)-1UL;
                }
                record[0]=n | (017UL<<DSH_RECORD_MASK_SHIFT) |
                    (1UL<<DSH_RECORD_TYPE_SHIFT);
                for (i=0U;i<DSH_S6_MAX_WORDS+2U;++i)
                        record[i+1U]=i<used ? fixed.words[i] : 0777777777777UL;
                for(i=0U;i<DSH_S6_MAX_WORDS+3U;++i) saved[i]=record[i];
                for(i=0U;i<64U;++i)
                        if(dsh_record_get(record,i)!=(i<n ?
                            040+(int)((i*13U+n)&077U) : -1)) return 1;
                if(dsh_record_get(record,64U)!=-1 ||
                    dsh_record_get(0,0U)!=-1) return 2;
                for(d=0U;d<=64U;++d) {
                        dsh_s6_clear(&expect);
                        dsh_s6_clear(&dest.word);
                        for(i=0U;i<d;++i) {
                                bits=(i*17U+d)&077U;
                                if(dsh_s6_append(&expect,040+(int)bits) ||
                                    dsh_s6_append(&dest.word,040+(int)bits)) return 3;
                        }
                        want=d+n>64U ? -1:0;
                        for(i=0U;i<n && expect.len<64U;++i)
                                if(dsh_s6_append(&expect,
                                    040+(int)((i*13U+n)&077U))) return 4;
                        rc=dsh_s6_append_record(&dest.word,record);
                        if(rc!=want || !same()) return 5;
                        dsh_s6_clear(&dest.word);
                        for(i=0U;i<d;++i)
                                if(dsh_s6_append(&dest.word,
                                    040+(int)((i*17U+d)&077U))) return 6;
                        rc=dsh_s6_append_s6(&dest.word,&fixed);
                        if(rc!=want || !same()) return 7;
                        dsh_s6_clear(&dest.word);
                        for(i=0U;i<d;++i)
                                if(dsh_s6_append(&dest.word,
                                    040+(int)((i*17U+d)&077U))) return 9;
                        rc=dsh_s6_append_words_v209(&dest.word,n,record+1);
                        if(rc!=want || !same()) return 10;

                }
        }
        dsh_s6_clear(&dest.word);
        record[0]=67U;
        fixed.len=67U;
        if(dsh_s6_append_record(&dest.word,record)!=-1 ||
            dsh_s6_append_s6(&dest.word,&fixed)!=-1 ||
            dsh_s6_append_record(&dest.word,0)!=-1 ||
            dsh_s6_append_s6(&dest.word,0)!=-1 ||
            dsh_s6_append_record(0,record)!=-1 ||
            dsh_s6_append_s6(0,&fixed)!=-1 ||
            dsh_s6_append_words_v209(&dest.word,67U,record+1)!=-1 ||
            dsh_s6_append_words_v209(&dest.word,1U,0)!=-1 ||
            dsh_s6_append_words_v209(0,1U,record+1)!=-1 || dest.word.len) return 8;
        return 0;
}
