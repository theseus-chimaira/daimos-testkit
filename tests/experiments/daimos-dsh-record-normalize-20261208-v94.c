/* All valid lengths and combinations of the four packed mask lanes.
 * The common copy may write trailing masks, but not outside scratch;
 * the counted syscall sees only the header and actual payload. */
#include "dsh.h"
#include "dsh_lex.h"
#include "u.h"
kword_t __test_exit;
#define GUARD 012345670123UL
static kword_t src[U_PATH_WORDS+2U], out[U_PATH_WORDS+2U];
#include "normalize-v94.inc"
int main(void)
{
        int len, mask, i, words, full;
        kword_t header;
        for (len=0; len<=(int)DSH_S6_MAX_CHARS; ++len) {
                words=(len+5)/6;
                for (mask=0; mask<16; ++mask) {
                        for(i=0; i<(int)(U_PATH_WORDS+2U); ++i) {
                                src[i]=GUARD;
                                out[i]=GUARD;
                        }
                        header=((kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT)|
                            ((kword_t)mask<<DSH_RECORD_MASK_SHIFT)|len;
                        src[1]=header;
                        for(i=1;i<=words;++i)src[i+1]=0414243444546UL+i;
                        full=words;
                        for(i=0;i<4;++i)
                                if(mask&(1<<i))src[++full+1]=0100000000000UL+i;
                        normalize(src+1,out+1);
                        if(out[1]!=(kword_t)len || src[1]!=header)return 1;
                        for(i=1;i<=words;++i)
                                if(out[i+1]!=0414243444546UL+i)return 2;
                        if(src[0]!=GUARD || src[U_PATH_WORDS+1U]!=GUARD ||
                            out[0]!=GUARD || out[U_PATH_WORDS+1U]!=GUARD)return 3;
                        /* Neither implementation may write outside the
                         * full original record, even inside scratch. */
                        for(i=full+2;i<(int)(U_PATH_WORDS+2U);++i)
                                if(out[i]!=GUARD)return 4;
                }
        }
        return 0;
}
