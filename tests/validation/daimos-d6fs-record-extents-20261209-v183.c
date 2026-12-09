/* Seven inline extents, final successor occupied by a separate file.
 * A rejected cross-boundary append must not publish even its first words.
 * Existing capacity and later contiguous growth must still work. */
#include "u.h"
#define SEED 0123456700000UL
#define REC 0234567000000UL
static kword_t path[U_PATH_WORDS],data[31];
static int fail(unsigned int n)
{
        (void)u_puts(1,"RECORD EXTENTS FAIL ");(void)u_put_uint(1,n);(void)u_crlf(1);return 1;
}
static int verify(unsigned int appended)
{
        unsigned int i,off=0,n,total=892U+appended;
        int fd=dsys_open(path,SYS_O_RDONLY);
        if(fd<0) return 1;
        while(off<total) {
                n=total-off;if(n>31U) n=31U;
                if(dsys_read_words(fd,data,n)!=n) return 2;
                for(i=0;i<n;++i) {
                        kword_t expected=off+i<892U?SEED+off+i:REC+off+i-892U;
                        if(data[i]!=expected) return 3;
                }
                off+=n;
        }
        if(dsys_read_words(fd,data,1U)!=0 || dsys_close(fd)) return 4;
        return 0;
}
static void fill(unsigned int off)
{
        unsigned int i;
        for(i=0;i<31U;++i) data[i]=REC+off+i;
}
int main(void)
{
        int fd,b;
        if(u_s6_pack(path,U_PATH_WORDS,"/CONFIG/REC183FULL") || verify(0)) return fail(1);
        fd=dsys_open(path,SYS_O_WRONLY|SYS_O_APPEND);if(fd<0) return fail(2);
        fill(0);
        if(dsys_write_words(fd,data,SYS_WRITE_RECORD_APPEND|31U)!=-1 || verify(0)) return fail(3);
        fill(0);
        if(dsys_write_words(fd,data,SYS_WRITE_RECORD_APPEND|4U)!=4 || verify(4)) return fail(4);
        fill(4);
        if(dsys_write_words(fd,data,SYS_WRITE_RECORD_APPEND|1U)!=-1 || verify(4)) return fail(5);
        if(u_s6_pack(path,U_PATH_WORDS,"/CONFIG/REC183BLOCK")) return fail(6);
        b=dsys_open(path,SYS_O_RDONLY);
        if(b<0 || dsys_read_words(b,data,1U)!=1 || data[0]!=0765432101234UL || dsys_close(b)) return fail(7);
        if(dsys_unlink(path) || u_s6_pack(path,U_PATH_WORDS,"/CONFIG/REC183FULL")) return fail(8);
        fill(4);
        if(dsys_write_words(fd,data,SYS_WRITE_RECORD_APPEND|31U)!=31 || dsys_close(fd) || verify(35)) return fail(9);
        /* Retain final file for independent host readback and extent audit. */
        (void)u_puts(1,"RECORD EXTENTS PASS");(void)u_crlf(1);return 0;
}
