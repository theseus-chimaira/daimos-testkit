#!/usr/bin/env python3
"""Size-only two-job alternative with one-bit recency, no traps.
The existing full-table STOP ownership contract requires review.
"""
from pathlib import Path
import subprocess
import sys
repo,root=map(Path,sys.argv[1:])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-trap-profile-20261209-v219.py')),str(repo),str(root)],
    check=True)
d=root/'userland/dsh'
p=d/'dsh.h'
s=p.read_text().replace('#define DSH_MAX_JOBS            4U',
    '#define DSH_MAX_JOBS            2U').replace('job_serial','job_recent_v219')
p.write_text(s)
p=d/'dsh_init.c'
p.write_text(p.read_text().replace('job_serial','job_recent_v219'))
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('static unsigned int\ndsh_job_serial(')
b=s.index('static void\ndsh_job_set_state(',a)
s=s[:a]+s[b:]
a=s.index('static int\ndsh_job_store(')
b=s.index('/* Common wait-event engine.',a)
t=s[a:b].replace('        unsigned int serial;\n','')
i=t.index('        serial =');j=t.index('        if (command',i)
t=t[:i]+'''        if(!was_used) st->job_recent_v219=i;
        st->jobs[i]->progress=*progress;
'''+t[j:]
s=s[:a]+t+s[b:]
a=s.index('        unsigned int number, serial, best_serial, state;',s.index('static int\ndsh_job_find('))
b=s.index('\n}',a)
t=s[a:b]
t=t.replace('unsigned int number, serial, best_serial, state;','unsigned int number,state,n;').replace('int i, best, explicit_slot, explicit_group;','int i,explicit_slot,explicit_group;')
i=t.index('        best = -1;');j=t.index('                struct dsh_job *job',i)
t=t[:i]+'''        /* Two slots: test the newer one first, then the other.
         * A reused slot is newer only on publication of a new job. */
        for(n=0U;n<2U;++n) {
                i=(int)(st->job_recent_v219^n);
'''+t[j:]
i=t.index('                if (argc == 2U)');t=t[:i]+'''                return i;
        }
        return -1;'''
s=s[:a]+t+s[b:]
p.write_text(s)
