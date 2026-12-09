#!/usr/bin/env python3
"""Compare scoped PATH packet reuse without a persistent cache.

Retain the existing builder, exact first allocation and admission order.
Rebuild if a new path would exceed the retained capacity.
"""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('short','wide')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('static int\ndsh_launch_request_v228(')
s=s[:a]+'''/* Owned by one synchronous PATH search; never survives into WAIT,
 * nested evaluation or input collection. A null cache is the old path. */
struct dsh_path_packet_v231 {
        kword_t *block;
        int words,capacity,prefix;
};
static void
dsh_path_packet_clear_v231(struct dsh_path_packet_v231 *c)
{
        if(c->block && c->block!=dsh_run_block)
                dsh_heap_free(c->block);
        c->block=0;
}

'''+s[a:]
a=s.index('static int\ndsh_launch_request_v228(')
b=s.index('static int\ndsh_make_path(',a)
t=s[a:b].replace('unsigned int sections)','unsigned int sections,struct dsh_path_packet_v231 *cache)',1)
t=t.replace('        int words, pid;','        int words, pid, prefix=0, fixed=0, delta,i;\n        struct vfs_stat statbuf;')
i=t.index('        /* Explicit redirections')
t=t[:i]+'''        if(cache) {
                fixed=pgrp_mode==DSH_REPLACE?SYS_EXEC_V1_FIXED_WORDS:SYS_RUN_V2_FIXED_WORDS;
                prefix=fixed+1+((int)path->len+5)/6;
                if(cache->block) {
                        block=cache->block;
                        delta=prefix-cache->prefix;
                        words=cache->words+delta;
                        if(words>DSH_RUN_WORDS) return DSH_ERROR;
                        if(words<=cache->capacity) {
                                if(delta>0)
                                        for(i=cache->words;i>cache->prefix;--i)
                                                block[i-1+delta]=block[i-1];
                                else if(delta<0)
                                        for(i=cache->prefix;i<cache->words;++i)
                                                block[i+delta]=block[i];
                                if(dsh_s6_pack(path,block+fixed,prefix-fixed))
                                        return DSH_ERROR;
                                block[0]=SYS_RUN_HEADER(pgrp_mode==DSH_REPLACE?
                                    SYS_EXEC_VERSION_2:SYS_RUN_VERSION_2,words);
                                goto submit;
                        }
                        dsh_path_packet_clear_v231(cache);
                }
        }
'''+t[i:]
i=t.index('        /* RUN returns')
t=t[:i]+'''submit:
        if(cache) {
                cache->block=block;
                cache->words=words;
                cache->prefix=prefix;
        }
'''+t[i:]
# Capacity is set only for a freshly built packet. Reuse retains the
# original allocation size, so a shorter path does not shrink it.
t=t.replace('submit:\n','        if(cache) cache->capacity=block==dsh_run_block?DSH_RUN_LOCAL_WORDS:words;\nsubmit:\n',1)
t=t.replace('        if (block != dsh_run_block)\n                dsh_heap_free(block);','''        if(!cache && block!=dsh_run_block) dsh_heap_free(block);''')
t=t.replace('                if (dsh_path_exists(path))','''                if(cache) {
                        /* The packed path is already present; STAT must
                         * not overwrite the shared short RUN scratch. */
                        if(dsys_stat(block+fixed,&statbuf)==0) return 126;
                        return DSH_NOT_FOUND;
                }
                if (dsh_path_exists(path))''')
t=t.replace('dsh_launch_request_v228(s,p,a,v,i,o,m,g,r,0U)','dsh_launch_request_v228(s,p,a,v,i,o,m,g,r,0U,0)')
# For the short variant release wide packets immediately, and use
# packed STAT only while the cache actually owns the packet.
if variant=='short':
    t=t.replace('        if(cache) {\n                cache->block=block;', '''        if(cache && block!=dsh_run_block) cache=0;
        if(cache) {
                cache->block=block;''')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_launch_external(')
b=s.index('/* WHENCE and COMMAND',a)
t=s[a:b].replace('        int rc;','        int rc=DSH_NOT_FOUND;\n        struct dsh_path_packet_v231 cache={0,0,0,0};')
t=t.replace('                if(dsh_make_path(&path,&pval,start,i,name)) return DSH_ERROR;','                if(dsh_make_path(&path,&pval,start,i,name)) {rc=DSH_ERROR;break;}')
t=t.replace('                rc=dsh_launch_candidate_v211(st,&path,argc,argv,mode,pgrp,pidp);','''                rc=argc?dsh_launch_request_v228(st,&path,argc,argv,0,1,
                    mode,pgrp,pidp,0U,&cache):dsh_query_path(&path);''')
t=t.replace('                if(rc!=DSH_NOT_FOUND) return rc;','                if(rc!=DSH_NOT_FOUND) break;')
t=t.replace('        return DSH_NOT_FOUND;\n}', '        dsh_path_packet_clear_v231(&cache);\n        return rc;\n}',1)
s=s[:a]+t+s[b:]
p.write_text(s)
p=d/'dsh_pipe_worker_v155.h'
s=p.read_text().replace('dsh_snapshot_sections_v195(builtin));','dsh_snapshot_sections_v195(builtin),0);')
p.write_text(s)
