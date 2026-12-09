#!/usr/bin/env python3
"""Measure a private V214 minimal build without programmable traps."""
from pathlib import Path
import shutil
import sys
repo,root=map(Path,sys.argv[1:])
assert not root.exists()
root.mkdir()
(root/'system').symlink_to(repo/'system',target_is_directory=True)
u=root/'userland'
u.mkdir()
for p in (repo/'userland').iterdir():
    if p.name=='dsh':
        shutil.copytree(p,u/p.name)
    elif p.name=='Makefile':
        shutil.copy2(p,u/p.name)
    else:
        (u/p.name).symlink_to(p,target_is_directory=p.is_dir())
d=u/'dsh'
p=d/'dsh_exec.c';s=p.read_text()
a=s.index('/* Stable function slots, three bits per handler')
b=s.index('/* Both fixed strings',a)
s=s[:a]+'''#define DSH_WAIT_INTERRUPTED (-3)

'''+s[b:]
s=s.replace('        DSH_BI_TRAP,\n','').replace('                "TRAP",\n','').replace('        case DSH_BI_TRAP: return dsh_trap_set(st,argc,argv);\n','')
s=s.replace('dsh_trap_mode(dsh_trap_mask)','SYS_TTY_MODE_RAW').replace('                if (dsh_trap_pending & 7U) return DSH_ERROR;\n','')
p.write_text(s)
p=d/'dsh.h';s=p.read_text()
a=s.index('int dsh_trap_collect(void);');b=s.index(';',s.index('int dsh_trap_finish(',a))+1
s=s[:a]+'''/* No programmable handlers. Native default events and WAIT remain.
 * Preserve the explicit EXIT status at every shell termination path. */
#define dsh_trap_collect() 0
#define dsh_trap_poll(st) ((void)(st),0)
#define dsh_trap_finish(st,status) ((st)->exit_requested ? (int)(st)->exit_status : (status))
'''+s[b:]
p.write_text(s)
