#!/usr/bin/env python3
"""Compare bounded FD cleanup consolidation in private V228."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('pair','scope')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
a=s.index('/* Read while the worker runs:')
s=s[:a]+'''/* Start a pipe-connected worker; transfer just the parent endpoint.
 * Preserve close order, ownership on refusal, and the original status. */
static int
dsh_worker_pipe_v229(struct dsh_state *st,kword_t *command,int *fd,int *pid)
{
        kword_t pair=dsh_fd_pipe();
        int r,w,rc,keep,drop;
        if(pair==(kword_t)-1) return DSH_ERROR;
        r=(int)(pair>>18U);
        w=(int)(pair&0777777UL);
        if(command) {
                keep=r;drop=w;
                rc=dsh_launch_worker(st,command,0,w,pid);
        } else {
                keep=w;drop=r;
                rc=dsh_launch_worker(st,0,r,1,pid);
        }
        (void)dsh_fd_close(drop);
        if(rc) (void)dsh_fd_close(keep);
        else *fd=keep;
        return rc;
}

'''+s[a:]
a=s.index('static int\ndsh_capture_subst(')
b=s.index('        dsh_s6_clear(result);',a)
t=s[a:b].replace('        kword_t pair;\n','').replace('        int writefd;\n','')
i=t.index('        pair = dsh_fd_pipe();')
t=t[:i]+'''        rc=dsh_worker_pipe_v229(st,rec,&readfd,&pid);
        if(rc) return rc;
'''
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_exec_background_group(',s.index('static int\ndsh_group_transfer('))
b=s.index('        rc=dsh_group_transfer(write_fd,&header',a)
t=s[a:b].replace('kword_t pair, header;','kword_t header;').replace('int read_fd,write_fd,pid,rc;','int write_fd,pid,rc;')
i=t.index('        pair=dsh_fd_pipe();')
t=t[:i]+'''        rc=dsh_worker_pipe_v229(st,0,&write_fd,&pid);
        if(rc) return rc;
'''
s=s[:a]+t+s[b:]
if variant=='scope':
    # Explicit bounded cleanup: no global FD sweep. A failed close
    # remains owned, and unrelated or saved descriptors are untouched.
    a=s.index('/* OPEN/DUP/PIPE')
    s=s[:a]+'''static void
dsh_fd_release_v229(int fd)
{
        if(fd>=0) (void)dsh_fd_close(fd);
}

'''+s[a:]
    a=s.index('static int\ndsh_exec_pipeline(')
    b=s.index('static int\ndsh_exec_loop(',a)
    t=s[a:b]
    import re
    t=re.sub(r'if \((prev_read|next_read|next_write) >= 0\)\s+\(void\)dsh_fd_close\(\1\);',r'dsh_fd_release_v229(\1);',t)
    s=s[:a]+t+s[b:]
p.write_text(s)
