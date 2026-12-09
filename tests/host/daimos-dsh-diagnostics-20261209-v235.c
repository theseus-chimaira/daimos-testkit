/* Direct SIXBIT output, including every length and write-failure boundary. */
#include <stdio.h>
#include "dsh.h"

static char output[66];
static unsigned int used, fail_at;
static char attempts[128], expected[128];
static unsigned int calls, fail_call, wrong_fd;
static int diagnostic_mode;

int u_putc(int fd,int ch)
{
        if(diagnostic_mode) {
                unsigned int i=calls++;
                if(fd!=2)++wrong_fd;
                if(i>=sizeof(attempts))return 1;
                attempts[i]=(char)ch;
                return i==fail_call;
        }
        if(fd!=7 || used>=fail_at || used>=sizeof(output)) return 1;
        output[used++]=(char)ch;
        return 0;
}
/* Compare the old output sequence with the shared helper at every
 * attempted character failure, including failures that recover for
 * the following suffix or CRLF call. */
int u_puts(int fd,const char *s)
{
        while(*s) if(u_putc(fd,*s++))return 1;
        return 0;
}
int u_crlf(int fd)
{
        return u_putc(fd,13)!=0 || u_putc(fd,10)!=0;
}
static int diag_check_v235(void)
{
        struct dsh_s6 suffix;
        static const char *messages[]={"DSH: SYNTAX","DSH: JOB TABLE FULL",
            "DSH: CANNOT SHARE FILE POSITION","DSH: PROFILE: ",""};
        unsigned int i,n,j,k,tests=0;
        diagnostic_mode=1;
        dsh_s6_clear(&suffix);
        for(i=0;i<64U;++i)if(dsh_s6_append(&suffix,32+(int)i))return 6;
        for(i=0;i<sizeof(messages)/sizeof(messages[0]);++i)
            for(n=0;n<3U;++n) {
#ifndef DSH_DIAG_PARTS_V235
                if(n)continue;
#endif
                suffix.len=n==1U?0U:64U;
                for(j=0;j<110U;++j) {
                        calls=wrong_fd=0;fail_call=j;
                        (void)u_puts(2,messages[i]);
                        if(n)(void)dsh_s6_put(2,&suffix);
                        (void)u_crlf(2);
                        k=calls;
                        if(wrong_fd)return 7;
                        for(unsigned int a=0;a<k;++a)expected[a]=attempts[a];
                        calls=wrong_fd=0;
#ifdef DSH_DIAG_PARTS_V235
                        dsh_diag_parts_v235(messages[i],n?&suffix:0);
#else
                        dsh_diag_line_v235(messages[i]);
#endif
                        if(calls!=k||wrong_fd)return 8;
                        for(unsigned int a=0;a<k;++a)
                                if(attempts[a]!=expected[a])return 9;
                        ++tests;
                }
            }
        printf("V235 diagnostic FD/order/failure: %u comparisons PASS\n",tests);
        return 0;
}

int main(void)
{
        struct dsh_s6 s;
        unsigned int n,i,j;
        for(n=0U;n<=DSH_S6_MAX_CHARS;++n) {
                dsh_s6_clear(&s);
                for(i=0U;i<n;++i)
                        if(dsh_s6_append(&s,040+(int)(i%64U))) return 1;
                for(j=0U;j<=n;++j) {
                        used=0U; fail_at=j;
                        if(dsh_s6_put(7,&s)!=(j<n ? 1:0) || used!=j) return 2;
                        for(i=0U;i<j;++i)
                                if(output[i]!=(char)(040U+i%64U)) return 3;
                }
        }
        if(dsh_s6_put(7,0)!=-1) return 4;
        s.len=DSH_S6_MAX_WORDS*6U+1U;
        if(dsh_s6_put(7,&s)!=-1) return 5;
        puts("DSH direct packed output: 2145 length/failure cases PASS");
        return diag_check_v235();
}
