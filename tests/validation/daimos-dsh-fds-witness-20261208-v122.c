/* Native driver launches DSH with every standard-stream presence pattern
 * and inherited FD 7. Replacement verifies PID and exact FD ownership. */
#include "u.h"

static unsigned int append(kword_t *block,unsigned int off,const char *s)
{
        if (u_s6_pack(block+off, 12U, s)) return 0;
        return off+1U+((unsigned int)block[off]+5U)/6U;
}

static int fail(int code)
{
        (void)u_puts(1,"FDV122 FAIL ");
        (void)u_put_uint(1,(kword_t)code);
        (void)u_crlf(1);
        return 1;
}

int main(int argc,kword_t **argv,kword_t **envp)
{
        unsigned int mask,off,maps;
        kword_t block[48], status;
        struct sys_run_v2 *run=(struct sys_run_v2 *)block;
        int fd,pid,m;
        char arg[2];
        (void)envp;
        if (argc==4 && u_s6_eq(argv[1],"NEXT")) {
                pid=u_s6_uint(argv[2]+1,(unsigned int)argv[2][0],0U,10U,255U);
                m=u_s6_uint(argv[3]+1,(unsigned int)argv[3][0],0U,10U,7U);
                if (m<0 || pid!=dsys_getpid()) return 20;
                mask=(unsigned int)m|2U|(1U<<7U);
                for(fd=0;fd<16;++fd)
                        if ((dsys_dup2(fd,fd)>=0)!=((mask&(1U<<fd))!=0))
                                return 30+fd;
                return 0;
        }
        if(argc!=1)return fail(1);
        arg[1]=0;
        for(mask=0;mask<8;++mask){
                arg[0]=(char)('0'+mask);
                off=append(block,SYS_RUN_V2_FIXED_WORDS,"/SYSTEM/EXEC/DSH");
                off=append(block,off,"DSH");
                off=append(block,off,"/CONFIG/V122OUTER");
                off=append(block,off,arg);
                maps=1U;
                for(fd=0;fd<3;++fd)if(mask&(1U<<fd)){
                        block[off++]=SYS_RUN_FD_MAP(fd,fd);++maps;
                }
                block[off++]=SYS_RUN_FD_MAP(7,1);
                run->version_words=SYS_RUN_HEADER(SYS_RUN_VERSION_2,off);
                run->flags=SYS_RUN_PGRP_INHERIT;run->pgrp=0;
                run->fdmap_count=maps;run->argc=3U;run->envc=0;
                pid=dsys_run(run);
                if(pid<0 || dsys_wait((unsigned int)pid,&status,0U)!=pid)return fail(2);
                if(SYS_WAIT_STATUS_KIND(status)!=SYS_WAIT_EXITED || SYS_WAIT_STATUS_VALUE(status)!=0U){
                        (void)u_puts(1,"MASK:");(void)u_put_uint(1,mask);(void)u_crlf(1);
                        return fail((int)SYS_WAIT_STATUS_VALUE(status));
                }
        }
        (void)u_puts(1,"FDV122 PASS 8 MASKS PID INHERITED FD");
        (void)u_crlf(1);return 0;
}
