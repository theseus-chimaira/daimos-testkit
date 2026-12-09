/* Exact production append entry with injected provider boundary results.
 * This tests control flow, not physical block durability. */
#include "kcore.h"
#include "syscall.h"
static kword_t data[31];
kword_t d6fs_active_reader=1;
static unsigned int scenario,seen,bad;
int d6fs_provider_write_words(kword_t node,kword_t off,const kword_t *buf,unsigned int n);
int d6fs_provider_fcb(kword_t node,kword_t *fcb,kword_t *fi)
{
        if(seen || node!=1) ++bad;
        seen|=1U;
        if(scenario==1U) return -1;
        fi[0]=1;fi[1]=0;fi[7]=124;fcb[2]=124;
        return 0;
}
int d6fs_provider_resize_fcb(kword_t node,kword_t *fcb,kword_t *fi,kword_t size)
{
        if(seen!=1U || node!=1 || size!=0400000000233UL) ++bad;
        seen|=2U;
        if(scenario==2U) return -1;
        fcb[2]=155;fi[7]=155;
        return 0;
}
int d6fs_reader_write_words(kword_t reader,kword_t *fcb,kword_t off,const kword_t *buf,unsigned int n)
{
        if(seen!=3U || reader!=1 || fcb[2]!=155 || off!=124 || buf!=data || n!=31U) ++bad;
        seen|=4U;
        if(scenario==3U || scenario==9U) return -1;
        if(scenario==4U) return 30;
        return 31;
}
int d6fs_provider_abort_staged_growth(kword_t node,kword_t *fcb,kword_t *fi)
{
        if(seen!=7U || node!=1 || fcb[2]!=155 || fi[7]!=155) ++bad;
        seen|=8U;
        return scenario==9U?-1:0;
}
kword_t wall_time36(void) {return 0123456UL;}
int d6fs_reader_put_fcb(kword_t reader,unsigned int index,kword_t *fcb)
{
        if(seen!=7U || reader!=1 || index!=1U || fcb[2]!=155 || fcb[3]!=0123456UL) ++bad;
        seen|=16U;
        return scenario==5U || scenario==6U?-1:0;
}
int main(void)
{
        static const int result[7]={31,-1,-1,-1,-1,-2,-1};
        static const unsigned int events[7]={23,1,3,15,15,23,23};
        unsigned int i,flag=SYS_WRITE_RECORD_APPEND;
        int rc;
        for(i=0;i<7U;++i) {
                scenario=i;seen=bad=0;
                rc=d6fs_provider_write_words(1,(kword_t)-1,data,(i==6U?0U:flag)|31U);
                if(rc!=result[i] || seen!=events[i] || bad) return (int)i+1;
        }
        scenario=0;seen=bad=0;
        if(d6fs_provider_write_words(1,124,data,flag|31U)!=-1 || seen) return 8;
        if(d6fs_provider_write_words(1,(kword_t)-1,data,flag)!=-1 || seen) return 9;
        if(d6fs_provider_write_words(1,(kword_t)-1,data,flag|32U)!=-1 || seen) return 10;
        if(d6fs_provider_write_words(1,(kword_t)-1,data,flag|SYS_WRITE_PIPE_NOEVENT|1U)!=-1 || seen) return 11;
        scenario=9;seen=bad=0;
        if(d6fs_provider_write_words(1,(kword_t)-1,data,flag|31U)!=-1 || seen!=15U || bad) return 12;
        return 0;
}
