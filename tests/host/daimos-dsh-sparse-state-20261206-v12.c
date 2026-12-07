/* Exercise production alias expansion and numbered job slots, with
 * allocation accounting and explicit failure injection. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"

static unsigned int live, allocated, fail_alloc;

kword_t *dsh_heap_alloc(unsigned int words)
{
        kword_t *p;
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
static struct dsh_alias aliases[DSH_MAX_ALIASES];
static struct dsh_argv argv;
int dsh_heap_grow(kword_t *p,unsigned int n) { (void)p; (void)n; return 0; }
static struct dsh_mask masks[DSH_MAX_ARGS];

int main(void)
{
        struct dsh_s6 name, label;
        struct dsh_job *job;
        unsigned int i, serial, before;
        char key[2] = { 'A', 0 };

        for (i = 0U; i < DSH_MAX_ALIASES; ++i) {
                key[0] = (char)('A' + i);
                make_s6(&aliases[i].name, key);
                make_s6(&aliases[i].value, "  ECHO   A B  ");
                state.aliases[i] = &aliases[i];
                if (dsh_alias_find(&state, &aliases[i].name) != i)
                        return 1;
        }
        make_s6(&name, "MISSING");
        if (dsh_alias_find(&state, &name) != DSH_MAX_ALIASES)
                return 2;
        dsh_argv_init(&argv);
        make_s6(&name,"A");
        if(dsh_argv_insert(&argv,0U,&name)) return 3;
        make_s6(&name,"TAIL");
        if(dsh_argv_insert(&argv,1U,&name)) return 3;
        dsh_mask_set(&masks[1],0U);
        if(dsh_alias_expand(&state,&argv,masks) || argv.argc!=4U ||
            dsh_mask_test(&masks[1],0U) || !dsh_mask_test(&masks[3],0U) || allocated) return 3;
        for(i=0U;i<4U;++i) {
                static const char *const expected[]={"ECHO","A","B","TAIL"};
                if(dsh_s6_from_counted(&name,argv.index[i]) || !dsh_s6_eq_text(&name,expected[i])) return 3;
        }
        dsh_argv_init(&argv); make_s6(&name,"A");
        for(i=0U;i<DSH_MAX_ARGS;++i) if(dsh_argv_insert(&argv,i,&name)) return 4;
        if(dsh_alias_expand(&state,&argv,masks)==0 || argv.argc!=DSH_MAX_ARGS) return 4;
        make_s6(&aliases[0].value,"ECHO");
        if(dsh_alias_expand(&state,&argv,masks) || argv.argc!=DSH_MAX_ARGS) return 6;
        if(argv.data!=argv.local) dsh_heap_free(argv.data);
        dsh_argv_init(&argv); make_s6(&name,"A");
        if(dsh_argv_insert(&argv,0U,&name)) return 5;
        make_s6(&aliases[0].value," ");
        if(dsh_alias_expand(&state,&argv,masks)==0) return 5;

        make_s6(&label, "CAT");
        fail_alloc = 1U;
        if (dsh_job_store(&state, 10U, 11U, 2U, 0U, DSH_JOB_RUNNING,
            DSH_JOB_TTY_NONE, &label) >= 0 || state.jobs[0] != 0 || live)
                return 7;
        fail_alloc = 0U;
        for (i = 0U; i < DSH_MAX_JOBS; ++i)
                if (dsh_job_store(&state, 10U+i, 20U+i, 2U, i, DSH_JOB_RUNNING,
                    DSH_JOB_TTY_NONE, &label) != (int)i)
                        return 8;
        before = allocated;
        if (dsh_job_store(&state, 99U, 99U, 1U, 0U, DSH_JOB_RUNNING,
            DSH_JOB_TTY_NONE, &label) >= 0 || allocated != before)
                return 9;
        job = state.jobs[1];
        serial = dsh_job_serial(job);
        if (dsh_job_store(&state, 11U, 21U, 1U, 7U, DSH_JOB_STOPPED, 2U, 0) != 1 ||
            state.jobs[1] != job || allocated != before || dsh_job_serial(job) != serial ||
            dsh_job_status(job) != 7U || dsh_job_state(job) != DSH_JOB_STOPPED ||
            dsh_job_tty_mode(job) != 2U || !dsh_s6_eq_text(&job->command, "CAT"))
                return 10;
        dsh_job_release(&state, 1U);
        if (state.jobs[1] || dsh_job_store(&state, 99U, 99U, 1U, 0U,
            DSH_JOB_RUNNING, DSH_JOB_TTY_NONE, 0) != 1 || state.jobs[1]->command.len)
                return 11;
        for (i = 0U; i < DSH_MAX_JOBS; ++i)
                dsh_job_release(&state, i);
        if (live) return 12;
        puts("DSH sparse state: alias expansion and job ownership PASS");
        return 0;
}
