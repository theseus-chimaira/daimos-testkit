#!/usr/bin/env python3
"""Private combined V218-B / EXIT-only / two-slot job model.
Native job records are fixed, and new independent jobs are admitted
only with a free slot. Keep exact child and group wait semantics.
"""
from pathlib import Path
import subprocess
import sys
repo,root=map(Path,sys.argv[1:])
here=Path(__file__).parent
subprocess.run([sys.executable,str(here/'daimos-dsh-single-pass-20261209-v218b.py'),str(repo),str(root)],check=True)
d=root/'userland/dsh'
# Reuse measured EXIT-only and recency implementations from V219.
# Generate reference in a separate private tree, then transplant only
# the corresponding functions; no replacement of the V218 parser.
ref=root.parent/'scope-v219'
subprocess.run([sys.executable,str(here/'daimos-dsh-exit-trap-profile-20261209-v219.py'),str(repo),str(ref)],check=True)
tref=root.parent/'jobs-v219'
subprocess.run([sys.executable,str(here/'daimos-dsh-two-jobs-20261209-v219.py'),str(repo),str(tref)],check=True)
p=d/'dsh_exec.c';s=p.read_text()
r=(ref/'userland/dsh/dsh_exec.c').read_text()
a=s.index('/* Stable function slots, three bits per handler')
b=s.index('/* Both fixed strings',a)
s=s[:a]+r[r.index('#define DSH_WAIT_INTERRUPTED (-3)'):r.index('/* Both fixed strings')]+s[b:]
s=s.replace('dsh_trap_mode(dsh_trap_mask)','SYS_TTY_MODE_RAW').replace('                if (dsh_trap_pending & 7U) return DSH_ERROR;\n','')
a=s.index('static unsigned int\ndsh_job_serial(');b=s.index('static void\ndsh_job_set_state(',a)
s=s[:a]+s[b:]
r=(tref/'userland/dsh/dsh_exec.c').read_text()
a=s.index('static int\ndsh_job_find(');b=s.index('static void\ndsh_job_poll_one(',a)
s=s[:a]+r[r.index('static int\ndsh_job_find('):r.index('static void\ndsh_job_poll_one(')]+s[b:]
# Fixed backing storage and compact two-word job labels (six chars).
# No allocation/free in the publication path, including STOP.
a=s.index('static void\ndsh_job_release(');b=s.index('/* Common wait-event engine.',a)
s=s[:a]+'''static void
dsh_job_release(struct dsh_state *st,unsigned int slot)
{
        st->jobs[slot]=0;
}

/* At most two independent live job groups. Workers' exact scoped
 * children are not new independent jobs. Admission precedes RUN,
 * so a STOP can always publish without allocating memory. */
static int
dsh_job_admit_v220(struct dsh_state *st)
{
        if(dsh_pipeline_worker_active || !st->jobs[0] || !st->jobs[1])
                return 1;
        (void)u_puts(2,"DSH: JOB TABLE FULL");
        (void)u_crlf(2);
        return 0;
}

static int
dsh_job_store(struct dsh_state *st,
    const struct dsh_job_progress *progress,const struct dsh_s6 *command)
{
        unsigned int i;
        struct dsh_job *job;
        for(i=0;i<2U;++i)
                if(!st->jobs[i]) break;
        if(i==2U) return -1;
        job=&st->job_storage_v220[i];
        job->progress=*progress;
        job->label[0]=command?(command->len>6U?6U:command->len):0U;
        job->label[1]=command && command->len?command->words[0]:0;
        st->jobs[i]=job;
        st->job_recent_v219=i;
        return (int)i;
}

'''+s[b:]
s=s.replace('static int dsh_job_store(struct dsh_state *st,','static int dsh_job_admit_v220(struct dsh_state *st);\nstatic int dsh_job_store(struct dsh_state *st,',1)
s=s.replace('        int pid,rc;\n        rc=dsh_launch_external(st,argc,argv,name,','        int pid,rc;\n        if(!dsh_job_admit_v220(st)) return DSH_ERROR;\n        rc=dsh_launch_external(st,argc,argv,name,',1)
s=s.replace('        if (background && dsh_pipeline_worker_active) return 126;','        if (background && dsh_pipeline_worker_active) return 126;\n        if(!dsh_job_admit_v220(st)) return DSH_ERROR;',1)
a=s.index('static int\ndsh_exec_background_group(');b=s.index('        dsh_s6_clear(&label);',a)
s=s[:b]+'        if(!dsh_job_admit_v220(st)) return DSH_ERROR;\n'+s[b:]
s=s.replace('st->jobs[i]->command.len != 0U','st->jobs[i]->label[0] != 0U').replace('dsh_s6_put(1, &st->jobs[i]->command)','u_put_s6(1, st->jobs[i]->label)')
# Keep a short first-stage label, not a joined pipeline description.
a=s.index('static void\ndsh_pipeline_label(');b=s.index('static int\ndsh_s6_from_text(',a)
s=s[:a]+s[b:]
s=s.replace('        dsh_pipeline_label(stages, count, &label);','        if(dsh_s6_from_counted(&label,PF62_START(stages[0])))\n                dsh_s6_clear(&label);',1)
p.write_text(s)
p=d/'dsh.h';s=p.read_text().replace('#define DSH_MAX_JOBS            4U','#define DSH_MAX_JOBS            2U').replace('        struct dsh_s6 command;','        kword_t label[2];',1).replace('        unsigned int job_serial;','        unsigned int job_recent_v219;\n        struct dsh_job job_storage_v220[DSH_MAX_JOBS];',1)
s=s.replace('int dsh_trap_collect(void);\nint dsh_trap_poll(struct dsh_state *st);','#define dsh_trap_collect() 0\n#define dsh_trap_poll(st) ((void)(st),0)',1)
p.write_text(s)
p=d/'dsh_init.c';s=p.read_text().replace('st->job_serial','st->job_recent_v219');p.write_text(s)

# Private link pruning: do not modify shared libc or syscall sources.
import shutil
libc=root/'userland/libc'
source=libc.resolve()
libc.unlink()
shutil.copytree(source,libc)
p=root/'userland/Makefile';s=p.read_text()
s=s.replace('dsys_chdir dsys_getcwd \\', 'dsys_chdir \\',1)
s=s.replace('dsys_dup2 dsys_seek dsys_sleep','dsys_dup2 dsys_sleep',1)
p.write_text(s)
for file,first,last in (
    (d/'dsh_s6.c','unsigned int\ndsh_tok_kw(', 'unsigned int\ndsh_record_kw('),
    (d/'dsh_heap.c','kword_t *\ndsh_heap_try(', '/* Grow a live allocation'),
    (libc/'text.c','void\nu_text_close(', '#ifndef U_LIBC_PACKED_ONLY')):
    s=file.read_text()
    a=s.index(first)
    b=s.index(last,a)
    file.write_text(s[:a]+s[b:])
