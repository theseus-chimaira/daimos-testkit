/* Exercise the exact V87/V89 C job-store/find implementations. */
#include "dsh.h"
#include "dsh_heap.h"
#include "u.h"
kword_t __test_exit;
static struct dsh_state ref_state, new_state;
static kword_t pool[8][18];
static unsigned int allocated[8], refuse, live, bad;
static struct dsh_s6 command, arg;
static kword_t record[12];
kword_t *dsh_heap_alloc(unsigned int n)
{
        unsigned int i;
        if(refuse)return 0;
        if(n!=16U){++bad;return 0;}
        for(i=0;i<8U;++i)if(!allocated[i]) {
                allocated[i]=1;++live;
                pool[i][0]=012345UL;pool[i][17]=076543UL;
                return pool[i]+1;
        }
        ++bad;return 0;
}
void dsh_heap_free(kword_t *p)
{
        unsigned int i;
        for(i=0;i<8U;++i)if(p==pool[i]+1 && allocated[i]) {
                if(pool[i][0]!=012345UL || pool[i][17]!=076543UL)++bad;
                allocated[i]=0;--live;return;
        }
        ++bad;
}
#include "job-bodies-v89.h"
static int same(void)
{
        unsigned int i,j,n=0;
        struct dsh_job *a,*b;
        if(ref_state.job_serial!=new_state.job_serial || bad)return 1;
        for(i=0;i<DSH_MAX_JOBS;++i) {
                a=ref_state.jobs[i];b=new_state.jobs[i];
                if(!a || !b) {if(a!=b)return 2;continue;}
                n+=2;
                if(a->pgrp!=b->pgrp || a->last_pid!=b->last_pid ||
                    a->remaining!=b->remaining || a->meta!=b->meta ||
                    a->command.len!=b->command.len)return 3;
                for(j=0;j<11U;++j)if(a->command.words[j]!=b->command.words[j])return 4;
        }
        return n!=live;
}
static int store(unsigned int pgrp,unsigned int serial,unsigned int state,int cmd,int expected)
{
        int a,b;
        a=ref_job_store(&ref_state,pgrp,serial+1U,serial%25U,serial,state,serial%16U,cmd?&command:0);
        b=dsh_job_store(&new_state,pgrp,serial+1U,serial%25U,serial,state,serial%16U,cmd?&command:0);
        return a!=b || (expected!=-9 && a!=expected) || same();
}
static void drop(unsigned int i)
{
        if(ref_state.jobs[i])ref_job_release(&ref_state,i);
        if(new_state.jobs[i])dsh_job_release(&new_state,i);
}
static int select(const char *s,unsigned int argc)
{
        unsigned int i,j;
        dsh_s6_clear(&arg);
        while(*s)dsh_s6_append(&arg,*s++);
        if(dsh_s6_pack(&arg,record,12U))return 1;
        for(i=0;i<2U;++i)for(j=0;j<2U;++j)
                if(ref_job_find(&ref_state,argc,record,i,j)!=
                    dsh_job_find(&new_state,argc,record,i,j))return 2;
        return 0;
}
int main(void)
{
        unsigned int i,j;
        static const char *names[]={"","%","%0","%1","%2","%3","%4","%5","%X","1","2","3","4","5","6","7","0","A","327679","327680","999999999999"};
        dsh_s6_clear(&command);
        for(i=0;i<64U;++i)dsh_s6_append(&command,'A'+(int)(i%26U));
        ref_state.job_serial=new_state.job_serial=0777776U;
        for(i=1;i<=4U;++i)if(store(i,i,i%3U,1,(int)i-1))return 1;
        if(store(5,0,0,0,-1))return 2;
        drop(1);
        if(store(4,17,1,0,3)||store(5,2,2,1,1))return 3;
        drop(0);refuse=1;
        if(store(6,1,1,0,-1)||store(4,5,0,0,3))return 4;
        refuse=0;
        for(i=0;i<96U;++i) {
                if(i%3U==0U)drop(i%4U);
                if(store(1U+i%7U,i,i%3U,i&1U,-9))return 5;
                for(j=0;j<sizeof(names)/sizeof(names[0]);++j)
                        if(select(names[j],2U))return 6;
                if(select("",1U)||select("X",3U))return 7;
        }
        for(i=0;i<4U;++i)drop(i);
        return live || bad || same() ? 8:0;
}
