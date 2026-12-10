#!/usr/bin/env python3
"""Share job selection/continuation and counted variable operations."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('jobs','vars','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('jobs','both'):
    for name in ('wait','fg','bg'):
        old='static int dsh_builtin_'+name+'(struct dsh_state *st, unsigned int argc, kword_t **argv);\n'
        assert s.count(old)==1;s=s.replace(old,'')
    marker='static int dsh_builtin_jobs(struct dsh_state *st, unsigned int argc);'
    s=s.replace(marker,marker+'\nstatic int dsh_builtin_job_control_v247(struct dsh_state *,unsigned int,kword_t **,int);')
    old='''        case DSH_BI_WAIT: return dsh_builtin_wait(st,argc,argv);
        case DSH_BI_FG: return dsh_builtin_fg(st,argc,argv);
        case DSH_BI_BG: return dsh_builtin_bg(st,argc,argv);'''
    assert s.count(old)==1;s=s.replace(old,'''        case DSH_BI_WAIT: case DSH_BI_FG: case DSH_BI_BG:
                return dsh_builtin_job_control_v247(st,argc,argv,builtin);''')
    marker='static int\ndsh_wait_job_slot('
    a=s.index(marker)
    s=s[:a]+'''/* Both FG and BG resume a stopped group and publish only after CONT. */
static int
dsh_job_continue_v247(struct dsh_job_progress *j)
{
        if (dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
            SYS_EVENT_ARG(j->pgrp,SYS_EVENT_CONT)) < 0) return 1;
        dsh_job_set_state(j,DSH_JOB_RUNNING);
        return 0;
}

'''+s[a:]
    old='''        if (dsh_job_state(&job->progress) == DSH_JOB_STOPPED && !foreground)
                return 1;
        if (dsh_job_state(&job->progress) == DSH_JOB_STOPPED) {
                if (dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
                    SYS_EVENT_ARG(job->progress.pgrp, SYS_EVENT_CONT)) < 0) {
                        if (foreground && st->tty_attached)
                                dsh_tty_take(st);
                        return 1;
                }
                dsh_job_set_state(&job->progress, DSH_JOB_RUNNING);
        }'''
    assert s.count(old)==1;s=s.replace(old,'''        if (dsh_job_state(&job->progress) == DSH_JOB_STOPPED) {
                if (!foreground) return 1;
                if (dsh_job_continue_v247(&job->progress)) {
                        if (st->tty_attached) dsh_tty_take(st);
                        return 1;
                }
        }''')
    a=s.index('static int\ndsh_builtin_wait(');b=s.index('static int\ndsh_pipeline_collect(',a)
    s=s[:a]+'''/* WAIT without a selector consumes all jobs. FG/BG retain their
 * worker refusal and their distinct eligible-state filters. */
static int
dsh_builtin_job_control_v247(struct dsh_state *st,unsigned int argc,
    kword_t **argv,int op)
{
        unsigned int i;
        int slot,status=0;
        if (op==DSH_BI_WAIT) {
                if (argc>2U) return 2;
                if (argc!=2U) {
                        for(i=0U;i<DSH_MAX_JOBS;++i)
                                if(st->jobs[i]) status=dsh_wait_job_slot(st,i,0);
                        return status;
                }
        } else if (dsh_pipeline_worker_active) return 126;
        slot=dsh_job_find(st,argc,argv,op==DSH_BI_BG,op==DSH_BI_WAIT);
        if(slot<0) return -slot;
        if(op==DSH_BI_BG) return dsh_job_continue_v247(&st->jobs[slot]->progress);
        return dsh_wait_job_slot(st,(unsigned int)slot,op==DSH_BI_FG);
}

'''+s[b:]
if v in ('vars','both'):
    a=s.index('static int\ndsh_builtin_variables_v201(');b=s.index('/* All records are validated',a)
    s=s[:a]+'''/* Counted operands are already admitted by the evaluator. Borrow the
 * name directly; only split assignments and owned values need scratch. */
static int
dsh_builtin_variables_v201(struct dsh_state *st,unsigned int argc,
    kword_t **argv,int builtin)
{
        struct dsh_s6 name,value;
        const struct dsh_s6 *word;
        const kword_t *v;
        unsigned int vlen,i;
        int eq;

        if (builtin==DSH_BI_ALIAS && argc==1U) {
                for(i=0U;i<DSH_MAX_ALIASES;++i)
                        if(st->aliases[i]) {
                                (void)u_put_s6(1,st->aliases[i]);
                                (void)u_putc(1,'=');
                                (void)u_put_s6(1,dsh_alias_value_v200(st->aliases[i]));
                                (void)u_crlf(1);
                        }
                return 0;
        }
        if(argc!=2U) return DSH_ERROR;
        word=(const struct dsh_s6 *)argv[1];
        if(!word || word->len>DSH_S6_MAX_CHARS) return DSH_ERROR;
        if(builtin==DSH_BI_UNSET) return dsh_unset_var(st,word)!=0;
        if(builtin==DSH_BI_UNALIAS) {
                i=dsh_alias_find(st,word);
                if(i!=DSH_MAX_ALIASES) {
                        dsh_heap_free(st->aliases[i]);
                        st->aliases[i]=0;
                }
                return 0;
        }
        eq=dsh_find_equal_v232(word->words,word->len);
        if(eq<0 && builtin==DSH_BI_EXPORT) {
                v=dsh_var_view_v209(st,word,&vlen);
                dsh_s6_clear(&value);
                if(v) (void)dsh_s6_append_words_v209(&value,vlen,v);
                return dsh_assign_var(st,word,&value,1)!=0;
        }
        if(eq<0 || (eq==0 && builtin==DSH_BI_ALIAS) ||
            dsh_split_assignment_v232(word->words,word->len,(unsigned int)eq,
                &name,&value)) return DSH_ERROR;
        if(builtin==DSH_BI_EXPORT) return dsh_assign_var(st,&name,&value,1)!=0;
        i=dsh_alias_find(st,&name);
        if(i==DSH_MAX_ALIASES) {
                for(i=0U;i<DSH_MAX_ALIASES;++i)
                        if(!st->aliases[i]) break;
                if(i==DSH_MAX_ALIASES) return 1;
                st->aliases[i]=dsh_heap_alloc(DSH_ALIAS_PAIR_WORDS);
                if(!st->aliases[i]) return 1;
        }
        dsh_alias_store_v213(st->aliases[i],(const kword_t *)&name,
            (const kword_t *)&value);
        return 0;
}

'''+s[b:]
p.write_text(s)
