/* Exercise production alias expansion and numbered job slots, with
 * allocation accounting and explicit failure injection. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"

static unsigned int live, allocated, fail_alloc, attempts;

kword_t *dsh_heap_alloc(unsigned int words)
{
        kword_t *p;
        ++attempts;
        if (fail_alloc)
                return 0;
        p = malloc((words + 1U) * sizeof(*p));
        if (p == 0)
                return 0;
        *p = words;
        ++allocated;
        live += words;
        return p + 1;
}
void dsh_heap_free(kword_t *p)
{
        if (p != 0) {
                live -= p[-1];
                free(p - 1);
        }
}

static int make_s6(struct dsh_s6 *s, const char *text)
{
        dsh_s6_clear(s);
        while (*text)
                if (dsh_s6_append(s, *text++) != 0)
                        return -1;
        return 0;
}

static struct dsh_state state;
static kword_t aliases[DSH_MAX_ALIASES][DSH_ALIAS_PAIR_WORDS];
static struct dsh_argv argv;
static struct dsh_mask masks[DSH_MAX_ARGS];

/* Store the actual packed pair representation, with no legacy struct. */
static void set_alias(unsigned int slot,const char *key,const char *value)
{
        struct dsh_s6 text;
        kword_t name[DSH_REC_WORDS],body[DSH_REC_WORDS];
        if(make_s6(&text,key) || dsh_s6_pack(&text,name,DSH_REC_WORDS) ||
            make_s6(&text,value) || dsh_s6_pack(&text,body,DSH_REC_WORDS)) abort();
        dsh_alias_store(aliases[slot],name,body);
        state.aliases[slot]=aliases[slot];
}

static void clear_argv(void)
{
        while(argv.argc) dsh_heap_free(argv.index[--argv.argc]);
}

int main(void)
{
        struct dsh_s6 name;
        kword_t label[DSH_REC_WORDS];
        struct dsh_job_progress progress;
        struct dsh_job *job;
        unsigned int i,before,before_attempts;
        char key[2]={'A',0};

        for(i=0U;i<DSH_MAX_ALIASES;++i) {
                key[0]=(char)('A'+i);
                set_alias(i,key,"  ECHO   A B  ");
                make_s6(&name,key);
                if(dsh_alias_find(&state,&name)!=i) return 1;
        }
        make_s6(&name,"MISSING");
        if(dsh_alias_find(&state,&name)!=DSH_MAX_ALIASES) return 2;
        dsh_argv_init(&argv);
        make_s6(&name,"A");
        if(dsh_argv_insert(&argv,0U,&name)) return 3;
        make_s6(&name,"TAIL");
        if(dsh_argv_insert(&argv,1U,&name)) return 3;
        dsh_mask_set(&masks[1],0U);
        if(dsh_alias_expand(&state,&argv,masks) || argv.argc!=4U ||
            dsh_mask_test(&masks[1],0U) || !dsh_mask_test(&masks[3],0U) ||
            live!=8U) return 3;
        for(i=0U;i<4U;++i) {
                static const char *const expected[]={"ECHO","A","B","TAIL"};
                if(dsh_s6_from_counted(&name,argv.index[i]) ||
                    !dsh_s6_eq_text(&name,expected[i])) return 3;
        }
        clear_argv();
        if(live) return 3;
        make_s6(&name,"A");
        for(i=0U;i<DSH_MAX_ARGS;++i) if(dsh_argv_insert(&argv,i,&name)) return 4;
        before=allocated;
        if(!dsh_alias_expand(&state,&argv,masks) || argv.argc!=DSH_MAX_ARGS ||
            allocated!=before) return 4;
        set_alias(0U,"A","ECHO");
        if(dsh_alias_expand(&state,&argv,masks) || argv.argc!=DSH_MAX_ARGS) return 6;
        clear_argv();
        make_s6(&name,"A");
        if(dsh_argv_insert(&argv,0U,&name)) return 5;
        set_alias(0U,"A"," ");
        before=allocated;
        if(!dsh_alias_expand(&state,&argv,masks) || allocated!=before) return 5;
        clear_argv();
        if(live) return 5;

        /* Job publication must now succeed even when heap allocation is
         * refused: slots are resident, and admission rejects a full table. */
        make_s6(&name,"CAT");
        if(dsh_s6_pack(&name,label,DSH_REC_WORDS)) return 7;
        fail_alloc=1U;
        before=allocated; before_attempts=attempts;
        progress.meta=0;
        dsh_job_set_state(&progress,DSH_JOB_RUNNING);
        dsh_job_set_tty(&progress,DSH_JOB_TTY_NONE);
        for(i=0U;i<DSH_MAX_JOBS;++i) {
                progress.pgrp=10U+i; progress.last_pid=20U+i;
                progress.remaining=2U;
                dsh_job_set_status(&progress,i);
                if(dsh_job_store(&state,&progress,label)!=(int)i ||
                    state.jobs[i]!=&state.job_storage[i]) return 8;
        }
        if(allocated!=before || live || dsh_job_store(&state,&progress,label)>=0 ||
            allocated!=before) return 9;
        job=state.jobs[1];
        job->progress.remaining=1U;
        dsh_job_set_status(&job->progress,7U);
        dsh_job_set_state(&job->progress,DSH_JOB_STOPPED);
        dsh_job_set_tty(&job->progress,2U);
        if(state.jobs[1]!=job || allocated!=before ||
            dsh_job_status(&job->progress)!=7U ||
            dsh_job_state(&job->progress)!=DSH_JOB_STOPPED ||
            dsh_job_tty_mode(&job->progress)!=2U ||
            dsh_s6_from_counted(&name,job->label) ||
            !dsh_s6_eq_text(&name,"CAT")) return 10;
        dsh_job_release(&state,1U);
        if(state.jobs[1] || dsh_job_store(&state,&progress,0)!=1 ||
            state.jobs[1]!=job || state.jobs[1]->label[0]) return 11;
        for(i=0U;i<DSH_MAX_JOBS;++i) dsh_job_release(&state,i);
        if(live || allocated!=before || attempts!=before_attempts) return 12;
        puts("DSH sparse state: packed alias expansion and resident job ownership PASS");
        return 0;
}
