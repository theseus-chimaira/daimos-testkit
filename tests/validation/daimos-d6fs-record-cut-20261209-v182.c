/* One cross-block record, with marker-selected test-only kernel HALT.
 * Verification is read-only and compares every old/new word and exact EOF. */
#include "u.h"
#define SEED 0123456700000UL
#define RECORD 0234500000000UL
static kword_t path[U_PATH_WORDS], data[31];
static int fail(unsigned int n)
{
        (void)u_puts(1,"RECORD CUT FAIL ");(void)u_put_uint(1,n);(void)u_crlf(1);return 1;
}
int main(int argc,kword_t **argv)
{
        int fd,mode=0,rc;unsigned int i,j,n;
        if(argc!=2 || u_s6_pack(path,U_PATH_WORDS,"/CONFIG/REC180DATA")) return fail(1);
        if(u_s6_eq(argv[1],"STAGE")) mode=1;
        if(u_s6_eq(argv[1],"FIRST")) mode=2;
        if(u_s6_eq(argv[1],"LAST")) mode=3;
        if(u_s6_eq(argv[1],"PUBLISH")) mode=4;
        if(u_s6_eq(argv[1],"ZERO")) mode=5;
        if(u_s6_eq(argv[1],"MAP")) mode=6;
        if(u_s6_eq(argv[1],"SUMMARY")) mode=7;
        if(mode) {
                fd=dsys_open(path,SYS_O_WRONLY|SYS_O_APPEND);
                if(fd<0) return fail(2);
                if(dsys_seek(fd,0UL,SYS_SEEK_END)!=124UL) return fail(3);
                for(i=0;i<31U;++i) data[i]=RECORD+(kword_t)mode+((kword_t)i<<6U);
                (void)u_puts(1,"RECORD CUT START");(void)u_crlf(1);
                rc=dsys_write_words(fd,data,SYS_WRITE_RECORD_APPEND|31U);
                (void)u_puts(1,"RECORD CUT NOT TRIGGERED ");(void)u_put_octal(1,(kword_t)rc,12U);(void)u_crlf(1);
                (void)dsys_close(fd);return 2;
        }
        if(u_s6_eq(argv[1],"OLD")) n=124U;
        else if(u_s6_eq(argv[1],"NEW")) n=155U;
        else return fail(4);
        fd=dsys_open(path,SYS_O_RDONLY);if(fd<0) return fail(5);
        for(j=0;j<n/31U;++j) {
                if(dsys_read_words(fd,data,31U)!=31) return fail(6);
                for(i=0;i<31U;++i) {
                        kword_t expected=j<4U?SEED+j*31U+i:RECORD+4UL+((kword_t)i<<6U);
                        if(data[i]!=expected) return fail(7);
                }
        }
        if(dsys_read_words(fd,data,1U)!=0 || dsys_close(fd)) return fail(8);
        (void)u_puts(1,n==124U?"RECORD OLD EOF PASS":"RECORD NEW EOF PASS");(void)u_crlf(1);
        return 0;
}
