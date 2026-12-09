#!/usr/bin/env python3
"""Private V224 direct RUN packet reuse for contiguous heap arguments."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('#define DSH_ARGV_LOCAL_WORDS')
b=s.index('static void\ndsh_argv_init(',a)
layout=s[a:b]
s=s[:a]+s[b:]
a=s.index('static int\ndsh_build_run(')
s=s[:a]+layout+s[a:]
# Count/emit shared builder. For direct reuse, already placed argv payload
# must be skipped, not copied from pointers which temporarily denote header.
a=s.index('static int\ndsh_build_run(')
b=s.index('/* Namespace presence',a)
t=s[a:b].replace('unsigned int pgrp_mode, unsigned int pgrp)','unsigned int pgrp_mode, unsigned int pgrp, unsigned int packed)',1)
t=t.replace('        for (i = 0U; i < argc; ++i)','        used += packed;\n        for (i = 0U; !packed && i < argc; ++i)',1)
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_launch_path(')
b=s.index('static int\ndsh_make_path(',a)
t=s[a:b].replace('int *pidp)','int *pidp,struct dsh_argv *arena)',1)
t=t.replace('        int words, pid;','        int words, pid;\n        unsigned int packed=0U,prefix=0U,i;')
t=t.replace('fdmask, pgrp_mode, pgrp);','fdmask, pgrp_mode, pgrp,0U);',1)
i=t.index('                block = dsh_heap_alloc(')
j=t.index('        /* RUN returns',i)
t=t[:i]+'''                /* Only borrow a complete, physically ordered vector.
                 * COMMAND prefixes, alias/glob reordering and worker
                 * vectors fall back to the original builder. No new
                 * allocation is necessary when the heap can grow here. */
                if(arena && arena->data!=arena->local &&
                    counted==arena->index && argc==arena->argc &&
                    pgrp_mode!=DSH_REPLACE) {
                        for(i=0;i<argc;++i) {
                                if(counted[i]!=arena->data+packed) break;
                                packed+=1U+(unsigned int)(((int)counted[i][0]+5)/6);
                        }
                        if(i!=argc || packed!=arena->used ||
                            !dsh_heap_grow(arena->data,(unsigned int)words))
                                packed=0;
                }
                if(packed) {
                        block=arena->data;
                        prefix=SYS_RUN_V2_FIXED_WORDS+1U+
                            (unsigned int)(((int)path->len+5)/6);
                        for(i=packed;i;i--) block[prefix+i-1U]=block[i-1U];
                } else {
                        block=dsh_heap_alloc((unsigned int)words);
                        if(!block) return DSH_ERROR;
                }
                pid=dsh_build_run(block,(unsigned int)words,st,path,
                    argc,counted,infd,outfd,fdmask,pgrp_mode,pgrp,packed);
                if(pid!=words) {
                        if(packed) {
                                for(i=0;i<packed;++i) block[i]=block[prefix+i];
                                dsh_heap_trim(block,packed);
                        } else dsh_heap_free(block);
                        return DSH_ERROR;
                }
        }
'''+t[j:]
t=t.replace('        if (block != dsh_run_block)\n                dsh_heap_free(block);','''        /* Restore the borrowed vector before fallback, diagnostics or
         * WAIT. RUN has consumed the packet synchronously. */
        if(packed) {
                for(i=0;i<packed;++i) block[i]=block[prefix+i];
                dsh_heap_trim(block,packed);
        } else if(block!=dsh_run_block)
                dsh_heap_free(block);''',1)
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_launch_candidate_v211(')
b=s.index('/* WHENCE and COMMAND',a)
t=s[a:b].replace('int *pidp)','int *pidp,struct dsh_argv *arena)').replace('mode,pgrp,pidp);','mode,pgrp,pidp,arena);')
s=s[:a]+t+s[b:]
s=s.replace('SYS_RUN_PGRP_INHERIT, 0U, 0);','SYS_RUN_PGRP_INHERIT, 0U, 0,0);',1)
s=s.replace('DSH_REPLACE, 0U, 0);','DSH_REPLACE, 0U, 0,0);',1)
a=s.index('static int\ndsh_run_external(');b=s.index('/* Match the',a)
t=s[a:b].replace('const struct dsh_s6 *name)','const struct dsh_s6 *name,struct dsh_argv *arena)').replace('0U,&pid);','0U,&pid,arena);')
s=s[:a]+t+s[b:]
# Capture self-launch never owns the enclosing argv extent.
a=s.index('return dsh_launch_path(st, &path, command')
b=s.index(';',a)
s=s[:b].rstrip()[:-1]+',0)'+s[b:]
a=s.index('static int\ndsh_exec_simple_expanded(');b=s.index('static unsigned int\ndsh_job_status(',a)
t=s[a:b].replace('unsigned int pgrp, int *pidp)','unsigned int pgrp, int *pidp,struct dsh_argv *arena)',1)
t=t.replace('pgrp_mode, pgrp, pidp);','pgrp_mode, pgrp, pidp,arena);',1)
t=t.replace('dsh_run_external(st, argc, argv, &name);','dsh_run_external(st, argc, argv, &name,arena);')
t=t.replace('basein, baseout, pgrp_mode, pgrp, pidp);','basein, baseout, pgrp_mode, pgrp, pidp,&v);',1)
s=s[:a]+t+s[b:]
p.write_text(s)
p=d/'dsh_pipe_worker_v155.h'
s=p.read_text().replace('cmdc,cmdargs,0,1,0U,0U,0);','cmdc,cmdargs,0,1,0U,0U,0,0);')
p.write_text(s)
