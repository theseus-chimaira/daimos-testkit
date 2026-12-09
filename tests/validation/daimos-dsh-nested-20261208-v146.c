/* Native witness: exchange actual process group over a word pipe. */
#include "u.h"
int main(int argc,kword_t **argv)
{
        int group=dsys_procctl(SYS_PROCCTL_GETPGRP,0U);
        kword_t value;
        if(argc!=2 || group<=0) return 2;
        if(u_s6_eq(argv[1],"SEND")) {
                value=(kword_t)group;
                return dsys_write_words(1,&value,1)!=1;
        }
        if(u_s6_eq(argv[1],"RELAY")) {
                if(dsys_read_words(0,&value,1)!=1 || value!=(kword_t)group)
                        return 3;
                return dsys_write_words(1,&value,1)!=1;
        }
        if(u_s6_eq(argv[1],"CHECK")) {
                if(dsys_read_words(0,&value,1)!=1 || value!=(kword_t)group)
                        return 3;
                return 0;
        }
        if(u_s6_eq(argv[1],"SLEEP")) {
                /* A failed second stage must not wait for this long sleep. */
                (void)dsys_sleep(6000U);
                return 4;
        }
        return 2;
}
