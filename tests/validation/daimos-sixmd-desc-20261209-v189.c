/* Native and hosted tests of the same production packed decoder. */
#include "sixmd-desc.h"
#include "sixmd-desc-corpus-v189.h"

unsigned long __test_exit;

int main(void)
{
        unsigned long words[SCD_MAX_WORDS];
        unsigned int i, j, n, o, a, pos;
        /* The host independently decoded every source declaration. */
        for (i=0,pos=0;i<corpus_count_v189;++i) {
                n=(unsigned int)corpus_v189[pos++];
                for(j=0;j<n;++j) words[j]=corpus_v189[pos++];
                if (!sixmd_desc_validate(words,n)) return 1;
                o=SCD_OPTIONS(words[0]);a=SCD_OPERANDS(words[0]);
                for(j=0;j<o;++j)
                        if(sixmd_desc_option(words,j)!=corpus_v189[pos++])return 2;
                for(j=0;j<a;++j)
                        if(sixmd_desc_operand(words,j)!=corpus_v189[pos++])return 3;
                /* A corrupt magic, version, reserved flag, or trailing
                 * word must fail before reading out of bounds. */
                words[0]^=1UL<<18;if(sixmd_desc_validate(words,n))return 4;
                words[0]^=1UL<<18;
                words[0]^=1UL<<14;if(sixmd_desc_validate(words,n))return 5;
                words[0]^=1UL<<14;
                words[0]|=6UL;if(sixmd_desc_validate(words,n))return 6;
                words[0]=corpus_v189[pos-o-a-n];
                if(sixmd_desc_validate(words,n-1U) ||
                   sixmd_desc_validate(words,n+1U))return 7;
        }
        /* Full-width seen-option bitmap, including the 36th option. */
        for(i=0;i<SCD_MAX_WORDS;++i)words[i]=0UL;
        words[0]=SCD_HEADER(36U,23U,SCD_ENDOPT);
        for(i=0;i<36U;++i) {
                j=i<26U?'A'+i:'0'+i-26U;
                words[1U+i/3U]|=(unsigned long)SCD_OPTION_CELL(j,i%10U)
                    <<(24U-12U*(i%3U));
        }
        for(i=0;i<23U;++i)
                words[13U+i/6U]|=(unsigned long)(1U+i%9U)<<(30U-6U*(i%6U));
        words[16]|=(unsigned long)(SCD_OPTIONAL|SCD_REPEAT)<<6U;
        if(!sixmd_desc_validate(words,17U))return 8;
        words[12]&=~07777UL;
        words[12]|=SCD_OPTION_CELL('8',0U);
        if(sixmd_desc_validate(words,17U))return 9;
        /* Invalid option class/reserved bits, malformed operand and pad. */
        words[12]&=~07777UL;words[12]|=SCD_OPTION_CELL('9',5U);
        words[12]|=020UL;if(sixmd_desc_validate(words,17U))return 10;
        words[12]&=~020UL;
        words[16]|=1UL;if(sixmd_desc_validate(words,17U))return 11;
        words[16]&=~1UL;
        words[13]|=(unsigned long)SCD_OPTIONAL<<30U;
        if(sixmd_desc_validate(words,17U))return 12;
        words[13]&=~((unsigned long)SCD_OPTIONAL<<30U);
        words[13]|=(unsigned long)SCD_REPEAT<<30U;
        if(sixmd_desc_validate(words,17U))return 13;
        words[13]&=~((unsigned long)SCD_REPEAT<<30U);
        words[13]&=~(017UL<<30U);
        if(sixmd_desc_validate(words,17U))return 14;
        words[0]=SCD_HEADER(1U,0U,0U);
        words[1]=(unsigned long)SCD_OPTION_CELL('A',1U)<<24U;
        if(!sixmd_desc_validate(words,2U))return 15;
        words[1]|=1UL;if(sixmd_desc_validate(words,2U))return 16;
        words[1]=0UL;if(sixmd_desc_validate(words,2U))return 17;
        words[0]=SCD_HEADER(0U,0U,0U);
        if(!sixmd_desc_validate(words,1U))return 18;
        if(sixmd_desc_validate(0,1U) ||
            sixmd_desc_validate(words,01000000U))return 19;
        /* All 12-bit option cells, including reserved classes and the
         * full SIXBIT alphabet. No unchecked field crosses a word. */
        words[0]=SCD_HEADER(1U,0U,0U);
        for(i=0;i<4096U;++i){
                unsigned int ch=i>>6,k=i&077U;
                int want=((ch>=041U&&ch<=072U)||(ch>=020U&&ch<=031U))&&k<=9U;
                words[1]=(unsigned long)i<<24U;
                if(sixmd_desc_validate(words,2U)!=want)return 20;
        }
        /* Every pair of operand cells, including invalid classes,
         * optional-to-required transitions and a nonfinal repeated operand. */
        words[0]=SCD_HEADER(0U,2U,0U);
        for(i=0;i<64U;++i)for(j=0;j<64U;++j){
                unsigned int first=i&017U,second=j&017U;
                int want=first&&first<=9U&&second&&second<=9U&&
                    !(i&SCD_REPEAT)&&(!(i&SCD_OPTIONAL)||(j&SCD_OPTIONAL));
                words[1]=((unsigned long)i<<30U)|((unsigned long)j<<24U);
                if(sixmd_desc_validate(words,2U)!=want)return 21;
        }
        return 0;
}
