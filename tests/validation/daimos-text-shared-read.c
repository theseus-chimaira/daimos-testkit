/* Exact shared-descriptor record reads must never borrow a later record.
 * Mock the word syscall with bounded short transfers and EOF/error. */
#include "text.h"
#define TEXT_HEADER (1UL << 30U)
#define GUARD 012345670123UL
static kword_t stream[100], out[34];
static unsigned int len, pos, chunk, failed, calls;
kword_t __test_exit;
int dsys_read_words(int fd,kword_t *buf,unsigned int n)
{
        unsigned int i;
        ++calls;
        if(fd!=0 || !n || failed)return -1;
        if(n>chunk)n=chunk;
        if(n>len-pos)n=len-pos;
        for(i=0;i<n;++i)buf[i]=stream[pos++];
        return (int)n;
}
int dsys_close(int fd)
{
        (void)fd;
        return -1;
}
static void record(unsigned int n)
{
        unsigned int i;
        stream[len++]=TEXT_HEADER|n;
        for(i=0;i<(n+5U)/6U;++i)stream[len++]=0414243444546UL;
}
static void reset(void)
{
        unsigned int i;
        pos=0;len=0;calls=0;failed=0;
        for(i=0;i<34U;++i)out[i]=GUARD;
}
static int shared(void)
{
        unsigned int i,start;
        reset();record(0);record(64);record(65);record(100);record(6);
        if(u_text_getpacked_fd(0,out+1U,11U)!=0 || pos!=1U)return 1;
        for(i=1;i<=11U;++i)if(out[i])return 2;
        if(u_text_getpacked_fd(0,out+1U,11U)!=64 || pos!=13U)return 3;
        if(u_text_getpacked_fd(0,out+1U,11U)!=65 || pos!=25U)return 4;
        for(i=0;i<34U;++i)out[i]=GUARD;
        if(u_text_getpacked_fd(0,out+1U,11U)!=U_TEXT_ERROR || pos!=43U)return 5;
        for(i=0;i<34U;++i)if(out[i]!=GUARD)return 6;
        if(u_text_getpacked_fd(0,out+1U,11U)!=6 || pos!=len || out[1]!=0414243444546UL)return 7;
        for(i=2;i<=11U;++i)if(out[i])return 8;
        if(out[0]!=GUARD || out[12]!=GUARD || u_text_getpacked_fd(0,out+1U,11U)!=U_TEXT_EOF)return 9;
        reset();record(64);--len;
        if(u_text_getpacked_fd(0,out+1U,11U)!=U_TEXT_ERROR || pos!=len)return 10;
        reset();stream[len++]=0;
        if(u_text_getpacked_fd(0,out+1U,11U)!=U_TEXT_ERROR || pos!=1U)return 11;
        reset();record(6);failed=1;
        if(u_text_getpacked_fd(0,out+1U,11U)!=U_TEXT_ERROR || pos)return 12;
        failed=0;start=calls;
        if(u_text_getpacked_fd(-1,out+1U,11U)!=U_TEXT_ERROR ||
            u_text_getpacked_fd(0,0,11U)!=U_TEXT_ERROR ||
            u_text_getpacked_fd(0,out+1U,0U)!=U_TEXT_ERROR || calls!=start)return 13;
        return 0;
}
#ifndef TEXT_DIRECT_ONLY
static int buffered(void)
{
        struct u_text_reader r;
        reset();record(6);record(100);record(0);record(64);
        if(u_text_open_fd(&r,0))return 1;
        if(u_text_getpacked(&r,out+1U,11U)!=6 || out[1]!=0414243444546UL)return 2;
        if(u_text_getpacked(&r,out+1U,11U)!=U_TEXT_ERROR)return 3;
        if(u_text_getpacked(&r,out+1U,11U)!=0 || out[1])return 4;
        if(u_text_getpacked(&r,out+1U,11U)!=64)return 5;
        if(u_text_getpacked(&r,out+1U,11U)!=U_TEXT_EOF || pos!=len)return 6;
        if(out[0]!=GUARD || out[12]!=GUARD)return 7;
        return 0;
}

/* Counted output and public wrapper admission, with the same stream. */
static int counted(void)
{
        struct u_text_reader r;
        unsigned int i, start;
        chunk = 3;
        reset();
        record(0);
        record(7);
        record(6);
        if (u_text_open_fd(&r,0)) return 31;
        start = calls;
        if (u_text_open_fd(0,0) != -1 || u_text_open_fd(&r,-1) != -1 ||
            u_text_getpacked(0,out,1) != U_TEXT_ERROR ||
            u_text_gets6(&r,0,3) != U_TEXT_ERROR ||
            u_text_gets6(&r,out,1) != U_TEXT_ERROR || calls != start)
                return 32;
        if (u_text_gets6(&r,out+1,4) != 0) return 33;
        for (i=1;i<=4;++i) if (out[i]) return 34;
        if (u_text_gets6(&r,out+1,4) != 7 || out[1] != 7 ||
            out[2] != 0414243444546UL || out[3] != 0414243444546UL || out[4])
                return 35;
        if (u_text_gets6(&r,out+1,2) != 6 || out[1] != 6 ||
            out[2] != 0414243444546UL) return 36;
        if (u_text_gets6(&r,out+1,4) != U_TEXT_EOF || out[1] != 6 ||
            out[0] != GUARD || out[5] != GUARD) return 37;
        return 0;
}
#endif

int main(void)
{
        int rc;
        for(chunk=1;chunk<=20U;++chunk) {
                rc=shared();if(rc)return rc;
#ifndef TEXT_DIRECT_ONLY
                rc=buffered();if(rc)return 20+rc;
#endif
        }
#ifndef TEXT_DIRECT_ONLY
        return counted();
#else
        return 0;
#endif
}
