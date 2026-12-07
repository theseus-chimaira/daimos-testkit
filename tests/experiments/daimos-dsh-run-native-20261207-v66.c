/* Exercise the actual generated V66 RUN builder against the V64
 * C builder. Both run on PDP-6, with the native one-word variable
 * descriptors. Verify exact partial writes, not just final blocks. */
#include "dsh.h"
#include "syscall.h"
#include "u.h"
#define DSH_RUN_WORDS 192U
#include "run-builders-v66.inc"

kword_t __test_exit;
static struct dsh_state state;
static struct dsh_s6 path;
static kword_t args[24][12],*argv[24];
static kword_t env[16][22];
static kword_t result[194],ref[194];

static void fill(kword_t *p,unsigned int len,unsigned int seed)
{
        unsigned int i,n=(len+5U)/6U;
        for(i=0;i<n;++i)p[i]=0;
        for(i=0;i<len;++i)
                p[i/6U]|=(kword_t)((i*13U+seed)&63U)
                    <<(30U-6U*(i%6U));
}

static void arg(unsigned int slot,unsigned int len)
{
        args[slot][0]=len;
        fill(args[slot]+1U,len,slot);
        argv[slot]=args[slot];
}

static void var(unsigned int slot,unsigned int id,unsigned int nl,
    unsigned int vl)
{
        fill(env[id],nl,id+1U);
        fill(env[id]+(nl+5U)/6U,vl,id+2U);
        state.vars[slot].meta=DSH_VAR_EXPORTED |
            ((kword_t)nl<<DSH_VAR_NAME_SHIFT) |
            ((kword_t)vl<<DSH_VAR_VALUE_SHIFT) | (kword_t)env[id];
}

static void clear(void)
{
        unsigned int i;
        for(i=0;i<DSH_MAX_VARS;++i)state.vars[i].meta=0;
        path.len=16U;
        fill(path.words,path.len,7U);
}

static int check(unsigned int argc,int expected)
{
        unsigned int cap,i;
        int a,b;
        a=dsh_build_run(0,0,&state,&path,argc,argv,7,8,
            SYS_RUN_PGRP_NEW,0);
        b=ref_build_run(0,0,&state,&path,argc,argv,7,8,
            SYS_RUN_PGRP_NEW,0);
        if(a!=b || (expected!=0 && a!=expected))return 1;
        if(a<0)return 0;
        for(cap=0;cap<=(unsigned int)a;++cap) {
                for(i=0;i<194U;++i)result[i]=ref[i]=012345670123UL;
                a=dsh_build_run(result+1U,cap,&state,&path,argc,argv,
                    7,8,SYS_RUN_PGRP_NEW,0);
                b=ref_build_run(ref+1U,cap,&state,&path,argc,argv,
                    7,8,SYS_RUN_PGRP_NEW,0);
                if(a!=b || result[0]!=012345670123UL)return 2;
                for(i=0;i<194U;++i) {
                        if(result[i]!=ref[i])return 3;
                        if(i>cap && result[i]!=012345670123UL)return 4;
                }
        }
        return 0;
}

static int all_environment_lengths(void)
{
        unsigned int nl,vl,cap,n,i,used,old_used;
        int a,b;
        clear();
        for(nl=0;nl<=64U;++nl)for(vl=0;vl<=64U;++vl) {
                var(0U,0U,nl,vl);
                n=1U+(nl+vl+6U)/6U;
                for(cap=0U;cap<3U;++cap) {
                        unsigned int limit=cap==0U?0U:192U;
                        used=old_used=192U-n+(cap==2U);
                        for(i=0;i<194U;++i)result[i]=ref[i]=012345670123UL;
                        a=dsh_append_env_record(result+1U,limit,&used,&state.vars[0]);
                        b=ref_append_env_record(ref+1U,limit,&old_used,&state.vars[0]);
                        if(a!=b || used!=old_used)return 1;
                        for(i=0;i<194U;++i)if(result[i]!=ref[i])return 2;
                        if(result[0]!=012345670123UL ||
                            result[193]!=012345670123UL)return 3;
                }
        }
        for(i=0;i<3U;++i) {
                state.vars[0].meta=i==0U?0UL:
                    ((kword_t)65U<<(i==1U?DSH_VAR_NAME_SHIFT:DSH_VAR_VALUE_SHIFT))|
                    (kword_t)env[0];
                used=old_used=0U;
                a=dsh_append_env_record(result,192U,&used,&state.vars[0]);
                b=ref_append_env_record(ref,192U,&old_used,&state.vars[0]);
                if(a!=-1 || a!=b || used || old_used)return 4;
        }
        return 0;
}

int main(void)
{
        unsigned int i;
        int rc;
        rc=all_environment_lengths();if(rc)return 80+rc;
        clear();
        rc=check(0U,13);if(rc)return 10+rc;
        clear();
        path.len=64U;fill(path.words,path.len,11U);
        for(i=0;i<8U;++i)arg(i,i*7U);
        var(1U,0U,5U,7U);var(31U,1U,6U,0U);
        var(63U,2U,7U,11U);
        state.vars[2].meta=0777777UL; /* not exported */
        rc=check(8U,0);if(rc)return 20+rc;
        clear();
        for(i=0;i<14U;++i)arg(i,64U);
        arg(14U,60U);
        rc=check(15U,192);if(rc)return 30+rc;
        arg(15U,0U);
        rc=check(16U,-1);if(rc)return 40+rc;
        clear();
        var(63U,0U,64U,37U);
        rc=check(0U,31);if(rc)return 50+rc;
        var(63U,0U,64U,38U);
        rc=check(0U,-1);if(rc)return 60+rc;
        clear();
        for(i=0;i<16U;++i)var(i*4U,i,i+1U,16U-i);
        rc=check(0U,0);if(rc)return 70+rc;
        return 0;
}
