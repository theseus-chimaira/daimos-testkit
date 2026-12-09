#!/usr/bin/env python3
"""V226 direct RUN reuse, with one common restoration/cleanup path."""
from pathlib import Path
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-direct-run-20261209-v226.py')),str(src),str(dst)],check=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
a=s.index('                if(pid!=words) {')
b=s.index('        /* Restore the borrowed vector',a)
s=s[:a]+'''                if(pid!=words) words=-1;
        }
        /* RUN consumes the packet synchronously. An unsuccessful
         * builder shares the same cleanup but never reaches RUN. */
        pid=-1;
        if(words>=0) {
                if(pgrp_mode==DSH_REPLACE)
                        pid=dsys_exec((struct sys_exec_v1 *)block);
                else
                        pid=dsys_run((struct sys_run_v2 *)block);
        }
'''+s[b:]
a=s.index('        if (pgrp_mode == DSH_REPLACE || pid < 0)')
s=s[:a]+'        if(words<0) return DSH_ERROR;\n'+s[a:]
p.write_text(s)
