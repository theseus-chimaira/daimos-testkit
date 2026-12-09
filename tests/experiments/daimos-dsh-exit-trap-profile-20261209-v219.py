#!/usr/bin/env python3
"""Private V214 minimal build with EXIT as the only programmable trap."""
from pathlib import Path
import subprocess
import sys
repo,root=map(Path,sys.argv[1:])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-trap-profile-20261209-v219.py')),str(repo),str(root)],
    check=True)
d=root/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('#define DSH_WAIT_INTERRUPTED (-3)')
b=a+len('#define DSH_WAIT_INTERRUPTED (-3)')
s=s[:a]+'''#define DSH_WAIT_INTERRUPTED (-3)

/* A single one-shot EXIT handler in the existing stable function table.
 * Asynchronous process events retain native default behavior. */
static unsigned int dsh_exit_trap_v219;
static int
dsh_trap_set(struct dsh_state *st,unsigned int argc,kword_t **argv)
{
        struct dsh_s6 name;
        const struct dsh_function_store *fn;
        (void)st;
        if(argc!=3U || dsh_s6_from_counted(&name,argv[1]) ||
            !dsh_s6_eq_text(&name,"EXIT") ||
            dsh_s6_from_counted(&name,argv[2])) return DSH_ERROR;
        if(dsh_s6_eq_text(&name,"-")) dsh_exit_trap_v219=0U;
        else {
                fn=dsh_find_function(&name);
                if(!fn || !fn->name) return DSH_ERROR;
                dsh_exit_trap_v219=(unsigned int)(fn-dsh_functions)+1U;
        }
        return 0;
}

int
dsh_trap_finish(struct dsh_state *st,int status)
{
        kword_t *argv[1];
        unsigned int slot=dsh_exit_trap_v219;
        if(st->exit_requested) status=(int)st->exit_status;
        st->exit_requested=0U;
        st->status=(unsigned int)status;
        if(slot) {
                dsh_exit_trap_v219=0;
                argv[0]=(kword_t *)dsh_functions[slot-1U].name;
                (void)dsh_exec_function(st,&dsh_functions[slot-1U],1U,argv);
                dsh_exit_trap_v219=0;
        }
        return st->exit_requested?(int)st->exit_status:status;
}
'''+s[b:]
s=s.replace('        DSH_BI_LOCAL\n','        DSH_BI_TRAP,\n        DSH_BI_LOCAL\n',1).replace('                "LOCAL",','                "TRAP",\n                "LOCAL",',1).replace('        case DSH_BI_LOCAL:','        case DSH_BI_TRAP: return dsh_trap_set(st,argc,argv);\n        case DSH_BI_LOCAL:',1)
p.write_text(s)
p=d/'dsh.h'
s=p.read_text().replace('#define dsh_trap_finish(st,status) ((st)->exit_requested ? (int)(st)->exit_status : (status))','int dsh_trap_finish(struct dsh_state *,int);')
p.write_text(s)
