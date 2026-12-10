#!/usr/bin/env python3
"""Compare common launch prefix, FD map and bounded packet completion."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]); variant=sys.argv[3]
assert variant in ('prefix','maps','finish','all')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if variant in ('prefix','all'):
    old='''                static const kword_t prefix[]={020UL,0176371636445UL,
                    0551745704543UL,0174463500000UL,3UL,0446350000000UL,
                    5UL,0156021242000UL};'''
    assert s.count(old)==1;s=s.replace(old,'')
    marker='static int\ndsh_build_request_v228('
    a=s.index(marker)
    s=s[:a]+'''/* Shared counted path/identity for all DSH worker modes.  The snapshot
 * adds its own mode record after the ordinary path and identity. */
static const kword_t dsh_worker_prefix_v248[]={020UL,0176371636445UL,
    0551745704543UL,0174463500000UL,3UL,0446350000000UL,
    5UL,0156021242000UL};

'''+s[a:]
    s=s.replace('sizeof(prefix)/sizeof(prefix[0])','sizeof(dsh_worker_prefix_v248)/sizeof(dsh_worker_prefix_v248[0])').replace('block[SYS_RUN_V2_FIXED_WORDS+i]=prefix[i];','block[SYS_RUN_V2_FIXED_WORDS+i]=dsh_worker_prefix_v248[i];')
    old='''        static const struct dsh_s6 path = { 020UL, { 0176371636445UL, 0551745704543UL, 0174463500000UL } };
        static kword_t identity[] = { 03UL, 0446350000000UL };'''
    assert s.count(old)==1;s=s.replace(old,'')
    s=s.replace('        argv[0] = identity;','        argv[0] = (kword_t *)dsh_worker_prefix_v248+4U;',1)
    s=s.replace('return dsh_launch_path(st, &path, command != 0 ? 3U : 2U,','return dsh_launch_path(st, (const struct dsh_s6 *)dsh_worker_prefix_v248, command != 0 ? 3U : 2U,',1)
if variant in ('maps','all'):
    a=s.index('static unsigned int\ndsh_run_fdmask_v202(');b=s.index('static int\ndsh_run_finish_v202(',a)
    s=s[:a]+'''static unsigned int
dsh_run_fdmask_v202(int infd,int outfd)
{
        unsigned int mask=7U;
        int fd;
        /* Probe only inherited slots; explicit private pipe endpoints
         * have already been admitted by the owning launch path. */
        for(fd=0;fd<3;++fd) {
                if((fd==0 && infd!=0) || (fd==1 && outfd!=1)) continue;
                if(dsys_dup2(fd,fd)<0) mask&=~(1U<<fd);
        }
        return mask;
}

'''+s[b:]
    old='''        if (mask&1U) block[used++]=SYS_RUN_FD_MAP(0U,(unsigned int)infd);
        if (mask&2U) block[used++]=SYS_RUN_FD_MAP(1U,(unsigned int)outfd);
        if (mask&4U) block[used++]=SYS_RUN_FD_MAP(2U,2U);'''
    assert s.count(old)==1;s=s.replace(old,'''        {
                unsigned int fd;
                for(fd=0U;mask;mask>>=1U,++fd)
                        if(mask&1U) block[used++]=SYS_RUN_FD_MAP(fd,
                            fd==0U?(unsigned int)infd:fd==1U?(unsigned int)outfd:2U);
        }''')
if variant in ('finish','all'):
    old='''        if ((unsigned int)words > DSH_RUN_LOCAL_WORDS) {
                block = dsh_heap_alloc((unsigned int)words);
                if (block == 0)
                        return DSH_ERROR;
                if (dsh_build_request_v228(block, (unsigned int)words, st, path,
                    argc, counted, infd, outfd, fdmask, pgrp_mode, pgrp,sections) != words) {
                        dsh_heap_free(block);
                        return DSH_ERROR;
                }
        }'''
    assert s.count(old)==1;s=s.replace(old,'''        if ((unsigned int)words > DSH_RUN_LOCAL_WORDS) {
                block = dsh_heap_alloc((unsigned int)words);
                if (!block) return DSH_ERROR;
                if (dsh_build_request_v228(block, (unsigned int)words, st, path,
                    argc, counted, infd, outfd, fdmask, pgrp_mode, pgrp,sections) != words)
                        goto pack_failed;
        }''')
    old='''        if (pidp != 0)
                *pidp = pid;
        return 0;
}'''
    assert s.count(old)==1;s=s.replace(old,'''        if (pidp != 0)
                *pidp = pid;
        return 0;
pack_failed:
        dsh_heap_free(block);
        return DSH_ERROR;
}''')
p.write_text(s)
