/* Native record append contract; ordinary word writes remain available. */
#include "u.h"
static kword_t path[U_PATH_WORDS], data[31], check[31];
static int fail(unsigned int n)
{
        (void)u_puts(1,"RECORD FAIL ");(void)u_put_uint(1,n);(void)u_crlf(1);
        return 1;
}
static int open_path(const char *name,unsigned int flags)
{
        if(u_s6_pack(path,U_PATH_WORDS,name)) return -1;
        return dsys_open(path,flags);
}
int main(void)
{
        unsigned int i,j;
        kword_t pair;
        int a,b,rd,wr;
        for(i=0;i<31U;++i) data[i]=012345670000UL+i;
        a=open_path("/CONFIG/REC172",SYS_O_WRONLY|SYS_O_CREAT|SYS_O_TRUNC);
        if(a<0) return fail(1);
        for(i=0;i<4U;++i) if(dsys_write_words(a,data,31U)!=31) return fail(2);
        if(dsys_write_words(a,data,SYS_WRITE_RECORD_APPEND|1U)!=-1 || dsys_close(a)) return fail(3);
        a=open_path("/CONFIG/REC172",SYS_O_WRONLY|SYS_O_APPEND);
        b=open_path("/CONFIG/REC172",SYS_O_WRONLY|SYS_O_APPEND);
        if(a<0||b<0) return fail(4);
        if(dsys_write_words(a,data,SYS_WRITE_RECORD_APPEND)!=-1 ||
            dsys_write_words(a,data,SYS_WRITE_RECORD_APPEND|32U)!=-1 ||
            dsys_write_words(a,data,SYS_WRITE_RECORD_APPEND|SYS_WRITE_PIPE_NOEVENT|1U)!=-1 ||
            dsys_write_words(a,(kword_t *)0777777UL,SYS_WRITE_RECORD_APPEND|31U)!=-1) return fail(5);
        if(dsys_seek(b,0UL,SYS_SEEK_SET)!=0UL) return fail(6);
        if(dsys_write_words(a,data,SYS_WRITE_RECORD_APPEND|31U)!=31 ||
            dsys_seek(a,0UL,SYS_SEEK_CUR)!=155UL) return fail(7);
        for(i=0;i<31U;++i) data[i]=076543210000UL+i;
        if(dsys_write_words(b,data,SYS_WRITE_RECORD_APPEND|31U)!=31 ||
            dsys_seek(b,0UL,SYS_SEEK_CUR)!=186UL || dsys_close(a)||dsys_close(b)) return fail(8);
        a=open_path("/CONFIG/REC172",SYS_O_RDONLY);
        if(a<0 || dsys_write_words(a,data,SYS_WRITE_RECORD_APPEND|1U)!=-1) return fail(9);
        for(j=0;j<6U;++j) {
                if(dsys_read_words(a,check,31U)!=31) return fail(10);
                for(i=0;i<31U;++i) if(check[i]!=(j<5U?012345670000UL:076543210000UL)+i) return fail(11);
        }
        if(dsys_read_words(a,check,1U)!=0 || dsys_close(a)) return fail(12);
        a=open_path("/TEMP/REC172",SYS_O_WRONLY|SYS_O_CREAT|SYS_O_APPEND);
        if(a<0 || dsys_write_words(a,data,SYS_WRITE_RECORD_APPEND|1U)!=-1 || dsys_close(a)) return fail(13);
        if(dsys_unlink(path)) return fail(14);
        pair=dsys_pipe();
        if(pair==(kword_t)-1) return fail(15);
        rd=(int)(pair>>18U);wr=(int)(pair&0777777UL);
        if(dsys_write_words(wr,data,SYS_WRITE_RECORD_APPEND|1U)!=-1 || dsys_close(wr) || dsys_close(rd)) return fail(16);
        if(dsys_write_words(1,data,SYS_WRITE_RECORD_APPEND|1U)!=-1) return fail(17);
        if(u_s6_pack(path,U_PATH_WORDS,"/CONFIG/REC172")||dsys_unlink(path)) return fail(18);
        (void)u_puts(1,"RECORD PASS");(void)u_crlf(1);return 0;
}
