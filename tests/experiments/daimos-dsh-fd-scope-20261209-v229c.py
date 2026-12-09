#!/usr/bin/env python3
"""V229: shared launch site and folded endpoint selection."""
from pathlib import Path
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-fd-scope-20261209-v229.py')),str(src),str(dst),'scope'],check=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
a=s.index('        if(command) {',s.index('dsh_worker_pipe_v229('))
b=s.index('        (void)dsh_fd_close(drop);',a)
s=s[:a]+'''        keep=command?r:w;
        drop=command?w:r;
        rc=dsh_launch_worker(st,command,command?0:r,command?w:1,pid);
'''+s[b:]
p.write_text(s)
