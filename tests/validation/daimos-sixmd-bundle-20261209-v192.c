/* Exact production binary search and decoder, borrowed descriptor mock.
 * Faults are injected at the I/O boundary, not by altering production C. */
#include "sixmd-bundle.h"
#include "dsys.h"
#include "sixmd-bundle-corpus-v192.h"

unsigned long __test_exit;
static unsigned long size, pos, fault_at, fault_word;
static unsigned int reads, seeks, fault_read, fault_seek, max_reads;
static unsigned int last_read;

kword_t dsys_seek(int fd,kword_t off,unsigned int whence)
{
        ++seeks;
        if(fd!=3 || seeks==fault_seek)return (kword_t)-1;
        if(whence==SYS_SEEK_END && off==0UL)pos=size;
        else if(whence==SYS_SEEK_SET && off<=size)pos=off;
        else return (kword_t)-1;
        return pos;
}
int dsys_read_words(int fd,kword_t *p,unsigned int n)
{
        unsigned int i;
        ++reads;last_read=n;
        if(fd!=3 || n>SCD_MAX_WORDS || pos>size || n>size-pos)return -1;
        if(reads==fault_read)return n? (int)n-1:0;
        for(i=0;i<n;++i,++pos)
                p[i]=pos==fault_at?fault_word:corpus_v192[pos];
        return (int)n;
}
static void reset(void)
{
        size=CORPUS_WORDS_V192;pos=0UL;fault_at=(unsigned long)-1;
        fault_word=0UL;reads=seeks=fault_read=fault_seek=last_read=0U;
}
int main(void)
{
        unsigned long out[SCD_MAX_WORDS+2U];
        unsigned int i,j,n,r,s,k;unsigned long at,offset,expected;
        for(i=0U;i<CASES_V192;++i) {
                reset();for(j=0;j<SCD_MAX_WORDS+2U;++j)out[j]=0777777777777UL;
                n=sixmd_bundle_find(3,cases_v192[i],out+1U);
                if(n!=cases_v192[i][5] || reads>9U || seeks>10U)return 1;
                if(reads>max_reads)max_reads=reads;
                if(out[0]!=0777777777777UL || out[SCD_MAX_WORDS+1U]!=0777777777777UL)return 2;
                for(j=0U;j<n;++j)if(out[j+1U]!=corpus_v192[cases_v192[i][4]+j])return 3;
                for(j=n+1U;j<SCD_MAX_WORDS+2U;++j)
                        if(out[j]!=0777777777777UL)return 4;
                /* The real DSH caller aliases key and result. Also exercise
                 * partial overlap and verify the untouched tail on misses. */
                for(k=1U;k<=2U;++k) {
                        reset();
                        for(j=0;j<SCD_MAX_WORDS+2U;++j)out[j]=0777777777777UL;
                        for(j=0;j<SCB_NAME_WORDS;++j)out[k+j]=cases_v192[i][j];
                        n=sixmd_bundle_find(3,out+k,out+1U);
                        if(n!=cases_v192[i][5] || reads>9U || seeks>10U)return 19;
                        for(j=0U;j<SCD_MAX_WORDS+2U;++j) {
                                if(j>0U && j<=n)
                                        expected=corpus_v192[cases_v192[i][4]+j-1U];
                                else if(j>=k && j<k+SCB_NAME_WORDS)
                                        expected=cases_v192[i][j-k];
                                else
                                        expected=0777777777777UL;
                                if(out[j]!=expected)return 20;
                        }
                }
        }
        /* First sorted key; inject every actual I/O call separately. */
        reset();if(!sixmd_bundle_find(3,cases_v192[0],out+1U))return 5;
        r=reads;s=seeks;
        for(i=1U;i<=r;++i){reset();fault_read=i;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 6;}
        for(i=1U;i<=s;++i){reset();fault_seek=i;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 7;}
        reset();fault_seek=1;
        if(sixmd_bundle_find(3,cases_v192[0],out+1U)||reads||seeks!=1U)return 21;
        reset();fault_at=0UL;fault_word=0UL;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 8;
        reset();fault_at=0UL;fault_word=SCB_HEADER(16383U);if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 9;
        reset();size=0UL;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 10;
        reset();size=5UL;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 11;
        at=5UL;offset=cases_v192[0][4];
        reset();fault_at=at;fault_word=0UL;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 12;
        reset();fault_at=at;fault_word=(18UL<<18)|offset;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 13;
        reset();fault_at=at;fault_word=(1UL<<18)|1UL;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 14;
        reset();fault_at=at;fault_word=(1UL<<18)|CORPUS_WORDS_V192;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 15;
        reset();fault_at=offset;fault_word=0UL;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 16;
        reset();size=offset;if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 17;
        reset();fault_at=0UL;fault_word=SCB_HEADER(0U);if(sixmd_bundle_find(3,cases_v192[0],out+1U))return 18;
        return 0;
}
