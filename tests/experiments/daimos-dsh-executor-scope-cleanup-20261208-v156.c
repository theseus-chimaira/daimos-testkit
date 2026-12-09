#include "dsh.h"
#include "dsh_lex.h"
#include "daimos-dsh-flat-arena-20261207-v63.h"
#include "text.h"
#include "daimos-dsh-parser-entries-20261208-v110.h"
#include "dsh_heap.h"
#include "s6_getopt-v1.h"
#include <stddef.h>


#define DSH_REC_WORDS (DSH_S6_MAX_WORDS + 1U)
#define DSH_RUN_WORDS 192U
/* Internal launch mode; never sent as a RUN process-group flag. */
#define DSH_REPLACE 3U
#define DSH_PIPE_MAX_STAGES ((DSH_PARSE_MAX_NODES + 1U) / 2U)

#define DSH_JOB_STATUS_MASK      0377UL
#define DSH_JOB_STATE_SHIFT      8U
#define DSH_JOB_STATE_MASK       03UL
#define DSH_JOB_TTY_SHIFT       10U
#define DSH_JOB_TTY_MASK         017UL
#define DSH_JOB_TTY_NONE         017U
#define DSH_JOB_SERIAL_SHIFT    14U
#define DSH_JOB_SERIAL_MASK 0777777UL

#define DSH_JOB_RUNNING           0U
#define DSH_JOB_STOPPED           1U
#define DSH_JOB_DONE              2U

/* Short requests and synchronous path operations share fixed scratch.
 * Wide RUN requests allocate only their preflight size, never 192 words
 * unconditionally. No nested shell evaluation occurs while it is live. */
#define dsh_run_block (dsh_transient_v43.run)
/* Path syscalls and RUN consume their input synchronously. A path record
 * is never live while constructing the RUN request (path is an s6 value). */
#define dsh_path_record dsh_run_block
/* AST memory is acquired for the actual parse, not charged to every shell
 * process at EXEC time.  Nested evaluation retains its own live arena. */
static unsigned int dsh_nodes_active;
static unsigned int dsh_pipeline_worker_active;
static int dsh_launch_pipeline_worker(struct dsh_state *,unsigned int,
    kword_t **,unsigned int,unsigned int,int *,const kword_t *,unsigned int);
static struct dsh_script *dsh_script_workspace;

/* Low 16 bits track executor-owned FILEs, not inherited descriptors.
 * A failed standard-stream rollback sets the spare bit. The evaluator
 * then terminates instead of executing another command with damaged FDs. */
#define DSH_FD_BROKEN 0200000U
static unsigned int dsh_owned_fds;

static int
dsh_fd_own(int fd)
{
        if (fd >= 0)
                dsh_owned_fds |= 1U << fd;
        return fd;
}

int
dsh_fd_close(int fd)
{
        int rc = dsys_close(fd);
        if (rc == 0)
                dsh_owned_fds &= ~(1U << fd);
        else if (fd < 3)
                dsh_owned_fds |= DSH_FD_BROKEN;
        return rc;
}

/* OPEN/DUP/PIPE use the lowest free slot. Keep private descriptors
 * above stderr even when the caller inherited a closed standard stream.
 * DUP2(fd,fd) is a nonmutating descriptor-presence check. The shell is
 * single-threaded, so an absent slot remains absent until our DUP2. */
static int
dsh_fd_private(int fd)
{
        int dest;

        dsh_fd_own(fd);
        if (fd < 0 || fd >= 3)
                return fd;
        for (dest = 3; dest < 16; ++dest)
                if (dsys_dup2(dest, dest) < 0)
                        break;
        if (dest < 16 && dsys_dup2(fd, dest) == dest) {
                dsh_fd_own(dest);
                if (dsh_fd_close(fd) == 0)
                        return dest;
                (void)dsh_fd_close(dest);
        } else
                (void)dsh_fd_close(fd);
        return -1;
}

int
dsh_fd_open(kword_t *path, unsigned int flags)
{
        if (dsh_owned_fds & DSH_FD_BROKEN)
                return -1;
        return dsh_fd_private(dsys_open(path, flags));
}

static int
dsh_fd_dup(int fd)
{
        return dsh_fd_private(dsys_dup(fd));
}

static kword_t
dsh_fd_pipe(void)
{
        kword_t pair;
        int r, w;
        if (dsh_owned_fds & DSH_FD_BROKEN)
                return (kword_t)-1;
        pair = dsys_pipe();
        if (pair == (kword_t)-1)
                return pair;
        r = (int)(pair >> 18U);
        w = (int)(pair & 0777777UL);
        dsh_fd_own(w);
        r = dsh_fd_private(r);
        if (r < 0) {
                (void)dsh_fd_close(w);
                return (kword_t)-1;
        }
        w = dsh_fd_private(w);
        if (w < 0) {
                (void)dsh_fd_close(r);
                return (kword_t)-1;
        }
        return ((kword_t)r << 18U) | (kword_t)w;
}

int
dsh_fd_status(struct dsh_state *st, int rc)
{
        if (dsh_owned_fds & DSH_FD_BROKEN) {
                st->exit_requested = 1U;
                st->exit_status = DSH_ERROR;
                return DSH_ERROR;
        }
        return rc;
}


static const kword_t *
ir58_arg(const kword_t *node, unsigned int i)
{
        node=PF62_START(node);
        while(i--)
                node += dsh_record_words(node);
        return node;
}

struct dsh_function_store {
        /* Counted name follows the postfix root. Null means free.
         * The preceding root owns the span and node count, so neither
         * a second allocation pointer nor a cached count is needed. */
        const kword_t *name;
};

static struct dsh_function_store dsh_functions[DSH_MAX_FUNCS];
/* Function definitions are optional: no persistent AST before first DEF. */
static unsigned int dsh_function_nodes_used;

static int dsh_wild_match(const struct dsh_s6 *value,
    const struct dsh_s6 *pattern, const struct dsh_mask *quote_mask,
    int first, int last);
static int dsh_job_store(struct dsh_state *st, unsigned int pgrp,
    unsigned int last_pid, unsigned int remaining, unsigned int status,
    unsigned int state, unsigned int tty_mode, const struct dsh_s6 *command);
static int dsh_builtin_jobs(struct dsh_state *st, unsigned int argc);
static int dsh_builtin_job_control(struct dsh_state *st,
    unsigned int argc,const kword_t *arg,int builtin);

static int dsh_execute_counted_file(struct dsh_state *st, kword_t *path);
static int dsh_exec_node(struct dsh_state *st,
    const kword_t *n);

/* Definitions fill the first vacant slot and never delete a slot.
 * Replacement publishes only after successful allocation and copy.
 * The occupied slots therefore form a dense prefix. Return a match
 * or its vacant insertion slot; lookup-only callers check the name. */
static struct dsh_function_store *
dsh_find_function(const struct dsh_s6 *name)
{
        struct dsh_function_store *slot;
        for (slot = dsh_functions; slot != dsh_functions+DSH_MAX_FUNCS; ++slot) {
                if (!slot->name)
                        return slot;
                if (dsh_s6_equal_record(name, slot->name))
                        return slot;
        }
        return 0;
}

static int
dsh_define_function(struct dsh_state *st,const kword_t *n)
{
        kword_t *body;
        struct dsh_s6 name;
        int needed, words, name_words;
        const kword_t *start,*root;
        kword_t *saved_name;
        int old_count;
        int i;
        struct dsh_function_store *slot;

        if (PF62_ARGC(*n) == 0U || !pf62_child(n,0U))
                return DSH_ERROR;
        if (dsh_s6_from_counted(&name, ir58_arg(n,0)) != 0)
                return DSH_ERROR;
        slot = dsh_find_function(&name);
        if (!slot)
                return DSH_ERROR;
        old_count = slot->name ? PF62_COUNT(slot->name[-1]) : 0;
        root=pf62_child(n,0U);
        needed=PF62_COUNT(*root);
        words=PF62_SPAN(*root);
        start=PF62_START(root);
        if ((int)dsh_function_nodes_used - old_count + needed >
            (int)DSH_FUNC_MAX_NODES)
                return DSH_ERROR;
        if (slot->name && st->call_depth != 0U)
                return DSH_ERROR;
        /* The converted name is a validated plain counted record. */
        name_words = dsh_record_words((const kword_t *)&name);
        body = dsh_heap_alloc(words+name_words);
        if (body == 0)
                return DSH_ERROR;
        for(i=0U;i<words;++i)
                body[i]=start[i];
        saved_name = body+words;
        (void)dsh_record_copy((const kword_t *)&name, saved_name);
        if (old_count != 0U)
                dsh_heap_free((kword_t *)PF62_START(slot->name-1));
        slot->name = saved_name;
        dsh_function_nodes_used = dsh_function_nodes_used - old_count + needed;
        return 0;
}

/* Loop control is local to the active script/function frame. A positive
 * request breaks N loops; a negative request continues the Nth loop.
 * Every crossed loop consumes exactly one level. No nonlocal jump can
 * bypass an evaluator's FILE, argv, or script cleanup. */
static unsigned int dsh_loop_depth;
static int dsh_loop_request;

static int
dsh_flow_pending(const struct dsh_state *st)
{
        return st->exit_requested || st->return_requested || dsh_loop_request;
}

/* 0: ordinary evaluation, 1: continue this loop, -1: leave this loop. */
static int
dsh_loop_flow(const struct dsh_state *st)
{
        if (st->exit_requested || st->return_requested)
                return -1;
        if (dsh_loop_request < 0)
                return ++dsh_loop_request == 0 ? 1 : -1;
        if (dsh_loop_request > 0) {
                --dsh_loop_request;
                return -1;
        }
        return 0;
}

/* Four explicit locals per function frame; saved descriptors own their
 * original payloads until unwind. An unset local reserves its slot and
 * name, so restoration never allocates and cannot fail under pressure. */
#define DSH_LOCAL_MAX 4U
struct dsh_local_save {
        unsigned int slot;
        struct dsh_var old;
        unsigned int opt_offset;
};
struct dsh_local_frame {
        unsigned int used;
        struct dsh_local_save saved[DSH_LOCAL_MAX];
};
static struct dsh_local_frame *dsh_local_frame;
static unsigned int dsh_opt_offset;

static void
dsh_local_restore(struct dsh_state *st, struct dsh_local_frame *frame)
{
        struct dsh_local_save *save;
        struct dsh_var *var;
        while (frame->used != 0U) {
                save = &frame->saved[--frame->used];
                var = &st->vars[save->slot];
                dsh_heap_free(DSH_VAR_PAYLOAD(var));
                *var = save->old;
                if (save->opt_offset != (unsigned int)-1)
                        dsh_opt_offset = save->opt_offset;
        }
}

static int
dsh_local_set(struct dsh_state *st, unsigned int argc, kword_t **argv)
{
        struct dsh_local_frame *frame = dsh_local_frame;
        struct dsh_local_save *save;
        struct dsh_var *var;
        struct dsh_s6 name, value;
        unsigned int i, j, nw, vw, slot, free_slot;
        kword_t *payload, *old;
        int ch;

        if (!frame || frame->used >= DSH_LOCAL_MAX || argc < 2U || argc > 3U ||
            dsh_s6_from_counted(&name, argv[1]) != 0 || !name.len)
                return DSH_ERROR;
        for (i = 0U; i < name.len; ++i) {
                ch = dsh_s6_get(&name, i);
                if (!(ch >= 'A' && ch <= 'Z') && ch != '_' &&
                    !(i && ch >= '0' && ch <= '9'))
                        return DSH_ERROR;
        }
        dsh_s6_clear(&value);
        if (argc == 3U && dsh_s6_from_counted(&value, argv[2]) != 0)
                return DSH_ERROR;
        nw = (name.len + 5U) / 6U;
        vw = (value.len + 5U) / 6U;
        free_slot = DSH_MAX_VARS;
        for (slot = 0U; slot < DSH_MAX_VARS; ++slot) {
                var = &st->vars[slot];
                if (!var->meta) {
                        if (free_slot == DSH_MAX_VARS) free_slot = slot;
                        continue;
                }
                if (((var->meta >> DSH_VAR_NAME_SHIFT) & DSH_VAR_LENGTH_MASK) != name.len)
                        continue;
                old = DSH_VAR_PAYLOAD(var);
                for (j = 0U; j < nw && old[j] == name.words[j]; ++j)
                        ;
                if (j == nw) break;
        }
        if (slot == DSH_MAX_VARS) slot = free_slot;
        if (slot == DSH_MAX_VARS) return DSH_ERROR;
        for (i = 0U; i < frame->used; ++i)
                if (frame->saved[i].slot == slot) return DSH_ERROR;
        payload = dsh_heap_alloc(nw + vw);
        if (!payload) return DSH_ERROR;
        for (i = 0U; i < nw; ++i) payload[i] = name.words[i];
        for (i = 0U; i < vw; ++i) payload[nw+i] = value.words[i];
        var = &st->vars[slot];
        save = &frame->saved[frame->used++];
        save->slot = slot;
        save->old = *var;
        save->opt_offset = (unsigned int)-1;
        if (dsh_s6_eq_text(&name,"OPTIND")) {
                save->opt_offset = dsh_opt_offset;
                dsh_opt_offset = 0U;
        }
        var->meta = 0400000000000UL | DSH_VAR_LOCAL |
            ((kword_t)name.len << DSH_VAR_NAME_SHIFT) |
            ((kword_t)value.len << DSH_VAR_VALUE_SHIFT);
#if defined(__PDP10__) || defined(__COMPILER_KCC__)
        var->meta |= (kword_t)(unsigned long)payload;
#else
        var->payload = payload;
#endif
        return 0;
}

static int
dsh_exec_function(struct dsh_state *st, const struct dsh_function_store *fn,
    unsigned int argc, kword_t **argv)
{
        kword_t **saved_counted;
        unsigned int saved_argc;
        int status;
        unsigned int saved_depth;
        struct dsh_local_frame frame;
        struct dsh_local_frame *saved_frame;

        if (st->call_depth >= DSH_FUNC_MAX_CALLS || argc == 0U)
                return DSH_ERROR;
        saved_argc = st->argc;
        saved_counted = st->counted_args;
        /* The caller owns argv until evaluation returns. SHIFT changes
         * only this view, never the outer argument records. $0 retains
         * the shell or script identity across function calls. */
        st->counted_args = argv + 1U;
        st->argc = argc - 1U;
        frame.used = 0U;
        saved_frame = dsh_local_frame;
        dsh_local_frame = &frame;
        ++st->call_depth;
        st->return_requested = 0U;
        st->return_status = 0U;
        saved_depth = dsh_loop_depth;
        dsh_loop_depth = 0U;
        status = dsh_exec_node(st,fn->name-1U);
        dsh_loop_depth = saved_depth;
        if (st->return_requested) {
                status = (int)st->return_status;
                st->return_requested = 0U;
        }
        dsh_local_restore(st, &frame);
        dsh_local_frame = saved_frame;
        --st->call_depth;
        st->counted_args = saved_counted;
        st->argc = saved_argc;
        return status;
}

/* Stable function slots, three bits per handler (0 = default). No copied
 * handler body and no asynchronous user callback. Pending events coalesce. */
static unsigned int dsh_trap_slots, dsh_trap_mask, dsh_trap_pending;
#define DSH_TRAP_BUSY 010U
#define DSH_WAIT_INTERRUPTED (-3)

static unsigned int
dsh_trap_mode(unsigned int mask)
{
        return mask & 1U ? SYS_TTY_MODE_SIGNALS : SYS_TTY_MODE_RAW;
}

/* Drain only when registered; GETEVENTS also returns nonfatal job notices,
 * which DSH observes through WAIT, not through the event bitmap. */
int
dsh_trap_collect(void)
{
        int events;
        if (dsh_trap_mask == 0U)
                return 0;
        events = dsys_procctl(SYS_PROCCTL_GETEVENTS, 0U);
        if (events < 0)
                return 0;
        events &= (int)dsh_trap_mask;
        dsh_trap_pending |= (unsigned int)events;
        return events != 0;
}

static int
dsh_trap_set(struct dsh_state *st, unsigned int argc, kword_t **argv)
{
        struct dsh_s6 name;
        const struct dsh_function_store *fn;
        unsigned int event, slot = 0U, mask, shift, oldmode, newmode;

        if (argc != 3U || dsh_s6_from_counted(&name, argv[1]) != 0)
                return DSH_ERROR;
        if (dsh_s6_eq_text(&name, "INT")) event = 0U;
        else if (dsh_s6_eq_text(&name, "TERM")) event = 1U;
        else if (dsh_s6_eq_text(&name, "HUP")) event = 2U;
        else if (dsh_s6_eq_text(&name, "EXIT")) event = 3U;
        else return DSH_ERROR;
        if (dsh_s6_from_counted(&name, argv[2]) != 0)
                return DSH_ERROR;
        if (!dsh_s6_eq_text(&name, "-")) {
                fn = dsh_find_function(&name);
                if (fn == 0 || !fn->name)
                        return DSH_ERROR;
                slot = (unsigned int)(fn - dsh_functions) + 1U;
        }
        if (event < 3U) {
                mask = dsh_trap_mask & ~(1U << event);
                if (slot) mask |= 1U << event;
                oldmode = dsh_trap_mode(dsh_trap_mask);
                newmode = dsh_trap_mode(mask);
                if (st->interactive && oldmode != newmode &&
                    dsys_procctl(SYS_PROCCTL_TTY_SETMODE,newmode) != (int)newmode)
                        return DSH_ERROR;
                if (dsys_procctl(SYS_PROCCTL_EVENTMASK,mask) < 0) {
                        if (st->interactive && oldmode != newmode)
                                (void)dsys_procctl(SYS_PROCCTL_TTY_SETMODE,oldmode);
                        return DSH_ERROR;
                }
                dsh_trap_mask = mask;
                if (!slot) dsh_trap_pending &= ~(1U << event);
        }
        shift = 3U * event;
        dsh_trap_slots = (dsh_trap_slots & ~(7U << shift)) | (slot << shift);
        return 0;
}

/* Execute with an empty positional view. Preserve $? and loop/function
 * ownership; EXIT requested by a handler remains an explicit shell exit. */
static void
dsh_trap_call(struct dsh_state *st, unsigned int event)
{
        unsigned int slot, status = st->status;
        kword_t *argv[1];
        slot = (dsh_trap_slots >> (3U * event)) & 7U;
        if (slot == 0U) return;
        argv[0] = (kword_t *)dsh_functions[slot - 1U].name;
        (void)dsh_exec_function(st, &dsh_functions[slot - 1U], 1U, argv);
        st->status = status;
}

int
dsh_trap_poll(struct dsh_state *st)
{
        unsigned int todo, event;
        (void)dsh_trap_collect();
        if ((dsh_trap_pending & DSH_TRAP_BUSY) || dsh_flow_pending(st) ||
            st->call_depth >= DSH_FUNC_MAX_CALLS)
                return 0;
        todo = dsh_trap_pending & 7U;
        if (!todo) return 0;
        dsh_trap_pending |= DSH_TRAP_BUSY;
        /* HUP, INT, TERM in native priority order; one batch per boundary. */
        for (event = 3U; event != 0U && !st->exit_requested; --event) {
                unsigned int e = event == 3U ? 2U : 2U - event;
                if (todo & (1U << e)) {
                        dsh_trap_pending &= ~(1U << e);
                        dsh_trap_call(st,e);
                }
        }
        dsh_trap_pending &= ~DSH_TRAP_BUSY;
        return 1;
}

int
dsh_trap_finish(struct dsh_state *st, int status)
{
        if (st->exit_requested) status = (int)st->exit_status;
        st->exit_requested = 0U;
        st->status = (unsigned int)status;
        (void)dsh_trap_poll(st);
        if (st->exit_requested) status = (int)st->exit_status;
        st->exit_requested = 0U;
        st->status = (unsigned int)status;
        dsh_trap_pending |= DSH_TRAP_BUSY;
        dsh_trap_call(st,3U);
        dsh_trap_slots &= 0777U; /* EXIT is one-shot, including re-registration. */
        dsh_trap_pending &= ~DSH_TRAP_BUSY;
        return st->exit_requested ? (int)st->exit_status : status;
}

static int
dsh_copy_range(struct dsh_s6 *dst, const struct dsh_s6 *src,
    int first, int last)
{
        int i;

        dsh_s6_clear(dst);
        for (i = first; i < last; ++i)
                if (dsh_s6_append(dst, dsh_s6_get(src, i)) != 0)
                        return -1;
        return 0;
}

static int
dsh_find_equal(const struct dsh_s6 *s)
{
        int i;

        for (i = 0U; i < (int)s->len; ++i)
                if (dsh_s6_get(s, i) == '=')
                        return (int)i;
        return -1;
}

/* All shell assignments of OPTIND, including an assignment of its current
 * value, reset the partial-option cursor. The scanner itself owns no state. */


int
dsh_assign_var(struct dsh_state *st, const struct dsh_s6 *name,
    const struct dsh_s6 *value, int exported)
{
        int rc = dsh_var_set(st, name, value, exported);
        if (rc == 0 && dsh_s6_eq_text(name, "OPTIND"))
                dsh_opt_offset = 0U;
        return rc;
}

static int
dsh_unset_var(struct dsh_state *st, const struct dsh_s6 *name)
{
        int rc = dsh_var_unset(st, name);
        if (rc == 0 && dsh_s6_eq_text(name, "OPTIND"))
                dsh_opt_offset = 0U;
        return rc;
}

/* Adapt the borrowed shell argument view without copying any payload. */
static const struct s6opt_word *
dsh_opt_word(struct dsh_state *st, kword_t **args, unsigned int count,
    unsigned int index, struct s6opt_word *word)
{
        if (index >= count)
                return 0;
        (void)st;
        word->len = (unsigned int)args[index][0];
        word->words = args[index] + 1U;
        return word;
}

/* GETOPTS is a shell adapter, not another option scanner. Only publication
 * and diagnostics depend on shell variables and native standard streams. */
/* Emit one complete diagnostic record. Native regular files and word
 * pipes do not accept terminal WRITECHAR text as an S6REC line. */
static void
dsh_diagnostic(const char *prefix,const struct dsh_s6 *suffix)
{
        kword_t rec[1U+(DSH_S6_MAX_CHARS+32U+5U)/6U];
        unsigned int i,n=0U;
        int ch;
        if (dsys_isatty(2)>=0) {
                (void)u_puts(2,prefix);
                (void)dsh_s6_put(2,suffix);
                (void)u_crlf(2);
                return;
        }
        (void)u_text_sink_flush();
        for (i=0U;i<sizeof(rec)/sizeof(rec[0]);++i) rec[i]=0;
        for (i=0U;prefix[i];++i,++n)
                rec[1U+n/6U]|=(kword_t)(prefix[i]-040)<<(30U-6U*(n%6U));
        for (i=0U;i<suffix->len;++i,++n) {
                ch=dsh_s6_get(suffix,i);
                rec[1U+n/6U]|=(kword_t)(ch-040)<<(30U-6U*(n%6U));
        }
        rec[0]=(1UL<<30U)|n;
        (void)u_write_words_all(2,rec,1U+(n+5U)/6U);
}

static int
dsh_getopts(struct dsh_state *st, unsigned int argc, kword_t **argv)
{
        struct dsh_s6 name, value, special;
        struct s6opt_word spec, word, next;
        struct s6opt_result r;
        const struct dsh_s6 *v;
        kword_t **args;
        unsigned int count, index, i;
        int ch, kind;

        if (argc < 3U || dsh_s6_from_counted(&name, argv[2]) != 0 ||
            name.len == 0U || dsh_s6_eq_text(&name, "OPTIND") ||
            dsh_s6_eq_text(&name, "OPTARG"))
                return 2;
        for (i = 0U; i < name.len; ++i) {
                ch = dsh_s6_get(&name, i);
                if (ch != '_' && !(ch >= 'A' && ch <= 'Z') &&
                    !(i != 0U && ch >= '0' && ch <= '9'))
                        return 2;
        }
        /* Both special names fit in one packed word. */
        dsh_s6_clear(&special);
        special.len = 6U;
        special.words[0] = 0576064515644UL;
        v = dsh_var_get(st, &special);
        index = 1U;
        if (v != 0) {
                ch = u_s6_uint(v->words, v->len, 0U, 10U, DSH_MAX_ARGS + 1U);
                if (ch <= 0)
                        return 2;
                index = (unsigned int)ch;
        }
        args = argc > 3U ? argv + 3U : st->counted_args;
        count = argc > 3U ? argc - 3U : st->argc;
        spec.words = argv[1] + 1U;
        spec.len = (unsigned int)argv[1][0];
        r.offset = v == 0 ? 0U : dsh_opt_offset;
        kind = s6_getopt_v1(&spec,
            dsh_opt_word(st, args, count, index - 1U, &word),
            dsh_opt_word(st, args, count, index, &next), &r);
        if (kind == S6OPT_BAD)
                return 2;
        index += r.advance;
        dsh_s6_clear(&value);
        if (r.arg.words != 0) {
                value.len = r.arg.len;
                u_s6_slice(value.words, r.arg.words, r.first, r.arg.len);
        } else if (kind == S6OPT_UNKNOWN || kind == S6OPT_MISSING) {
                if (r.silent)
                        (void)dsh_s6_append(&value, r.option);
                else {
                        (void)dsh_s6_append(&value,r.option);
                        dsh_diagnostic(kind == S6OPT_UNKNOWN ?
                            "GETOPTS: UNKNOWN OPTION: " : "GETOPTS: MISSING ARGUMENT: ",&value);
                }
                r.option = r.silent && kind == S6OPT_MISSING ? ':' : '?';
        }
        /* A present but empty option value is not an unset OPTARG. */
        special.words[0] = 0576064416247UL;
        if (r.arg.words != 0 || (r.silent && kind >= S6OPT_UNKNOWN)) {
                if (dsh_var_set(st, &special, &value, -1) != 0)
                        return 2;
        } else if (dsh_var_unset(st, &special) != 0)
                return 2;
        dsh_s6_clear(&value);
        (void)dsh_s6_append(&value, r.option);
        if (dsh_var_set(st, &name, &value, -1) != 0)
                return 2;
        special.words[0] = 0576064515644UL;
        dsh_s6_clear(&value);
        if (index >= 10U)
                (void)dsh_s6_append(&value, '0' + (int)(index / 10U));
        (void)dsh_s6_append(&value, '0' + (int)(index % 10U));
        if (dsh_var_set(st, &special, &value, -1) != 0)
                return 2;
        dsh_opt_offset = r.offset;
        return kind == S6OPT_END;
}

/* SET, EXPORT, ALIAS and bare assignments use the same split.
 * Callers retain their own policy for empty names and missing '='. */
static int
dsh_split_assignment(const struct dsh_s6 *word, unsigned int eq,
    struct dsh_s6 *name, struct dsh_s6 *value)
{
        if (dsh_copy_range(name, word, 0U, eq) != 0 ||
            dsh_copy_range(value, word, eq + 1U, word->len) != 0)
                return -1;
        return 0;
}

/* Bare assignment and SET/EXPORT have the same split-error status. */
static int
dsh_assign_pair(struct dsh_state *st, const struct dsh_s6 *word,
    unsigned int eq, int exported)
{
        struct dsh_s6 name, value;
        if (dsh_split_assignment(word, eq, &name, &value) != 0)
                return DSH_ERROR;
        return dsh_assign_var(st, &name, &value, exported) != 0;
}

/* Numeric builtins borrow a validated plain counted argv record. */
static int
dsh_parse_octal(const kword_t *s, unsigned int *vp)
{
        int v;
        if (s[0] > 3U)
                return -1;
        v = u_s6_uint(s+1, (unsigned int)s[0], 0U, 8U, 0777U);
        if (v < 0)
                return -1;
        *vp = (unsigned int)v;
        return 0;
}

static int
dsh_parse_uint(const kword_t *s, unsigned int first, unsigned int *vp)
{
        int v;
        /* Preserve the former prefix guard, including the final digit. */
        v = u_s6_uint(s+1, (unsigned int)s[0], first, 10U, 077777U * 10U + 9U);
        if (v < 0)
                return -1;
        *vp = (unsigned int)v;
        return 0;
}

static int
dsh_builtin_source(struct dsh_state *st, unsigned int argc, kword_t **argv)
{
        kword_t **saved_counted;
        unsigned int savedc;
        int rc;
        unsigned int saved_depth;

        if (argc < 2U)
                return 2;
        savedc = st->argc;
        saved_counted = st->counted_args;
        /* Without explicit arguments, inherit the caller's view. In
         * either case the caller's complete view is restored on return. */
        if (argc > 2U) {
                st->counted_args = argv + 2U;
                st->argc = argc - 2U;
        }
        saved_depth = dsh_loop_depth;
        dsh_loop_depth = 0U;
        rc = dsh_execute_counted_file(st, argv[1]);
        dsh_loop_depth = saved_depth;
        st->counted_args = saved_counted;
        st->argc = savedc;
        return rc;
}

/* Keep stable slot indices for listing and replacement. The qualified
 * native equal-record entry reads only significant words of either
 * plain counted input, including a short argv record. */
static int
dsh_alias_find(const struct dsh_state *st, const kword_t *name)
{
        int i;

        for (i = 0; i < (int)DSH_MAX_ALIASES; ++i)
                if (st->aliases[i] != 0 &&
                    dsh_s6_equal_record((const struct dsh_s6 *)name,
                        (const kword_t *)st->aliases[i]))
                        break;
        return i;
}

/* Each alias reserves the maximum combined pair extent. Replacement
 * never allocates, even under pressure. Name+value <=63 chars, so
 * their separate rounded payloads total at most 12 words. Two plain
 * headers make 14 words. The alias slots hold opaque pair pointers;
 * no original fixed struct member is dereferenced. */
#define DSH_ALIAS_PAIR_WORDS 14U
static kword_t *dsh_alias_value(kword_t *pair)
{
        return pair + 1 + ((int)pair[0] + 5) / 6;
}

/* One authoritative builtin-name table, shared by ordinary execution
 * and the pipeline-child admission check. The enum follows table order. */
enum dsh_builtin_id {
        DSH_BI_NONE = -1,
        DSH_BI_EXIT,
        DSH_BI_CD,
        DSH_BI_SET,
        DSH_BI_UNSET,
        DSH_BI_EXPORT,
        DSH_BI_UMASK,
        DSH_BI_SHIFT,
        DSH_BI_READ,
        DSH_BI_SOURCE,
        DSH_BI_DOT,
        DSH_BI_RETURN,
        DSH_BI_JOBS,
        DSH_BI_WAIT,
        DSH_BI_FG,
        DSH_BI_BG,
        DSH_BI_ALIAS,
        DSH_BI_EXEC,
        DSH_BI_WHENCE,
        DSH_BI_UNALIAS,
        DSH_BI_COMMAND,
        DSH_BI_GETOPTS,
        DSH_BI_BREAK,
        DSH_BI_CONTINUE,
        DSH_BI_TRAP,
        DSH_BI_LOCAL
};

/* Right-justify significant SIXBIT digits. Reject leading spaces,
 * so distinct lengths cannot alias. Ignore unused tail bits. */
static int
dsh_builtin_id(const struct dsh_s6 *name)
{
        static const kword_t names[] = {
                045705164UL, 04344UL, 0634564UL, 06556634564UL, 0457060576264UL, 06555416353UL, 06350514664UL, 062454144UL, 0635765624345UL, 016UL, 0624564656256UL, 052574263UL, 067415164UL, 04647UL, 04247UL, 04154514163UL, 045704543UL, 0675045564345UL
        };
        unsigned int i,n=name->len;
        kword_t key;
        if (n == 5U && name->words[0] >> 6U == 05457434154UL)
                return DSH_BI_LOCAL;
        if (n == 4U && name->words[0] >> 12U == 064624160UL)
                return DSH_BI_TRAP;
        if (n == 5U && name->words[0] >> 6U == 04262454153UL)
                return DSH_BI_BREAK;
        if (n == 8U && name->words[0] == 0435756645156UL &&
            name->words[1] >> 24U == 06545UL)
                return DSH_BI_CONTINUE;
        if (n == 7U) {
                if (name->words[0] == 0655641545141UL &&
                    (name->words[1] >> 30U) == 063UL)
                        return DSH_BI_UNALIAS;
                if (name->words[0] == 0435755554156UL &&
                    (name->words[1] >> 30U) == 044UL)
                        return DSH_BI_COMMAND;
                if (name->words[0] == 0474564576064UL &&
                    (name->words[1] >> 30U) == 063UL)
                        return DSH_BI_GETOPTS;
                return DSH_BI_NONE;
        }
        if(!n || n>6U || !(name->words[0]>>30U))
                return DSH_BI_NONE;
        key=name->words[0]>>(6U*(6U-n));
        for(i=0U;i<sizeof(names)/sizeof(names[0]);++i)
                if(key==names[i])
                        return (int)i;
        return DSH_BI_NONE;
}

/* READ consumes one bounded record, never reads ahead on shared stdin.
 * Validate every destination before consuming input. A single destination
 * receives the original line; multiple destinations split on SIXBIT space.
 * A nonempty terminal partial EOF is assigned with status 1. */
static int
dsh_read_builtin(struct dsh_state *st, unsigned int argc, kword_t **argv)
{
        struct dsh_s6 name, line, value;
        unsigned int i, j, pos, end;
        int ch, status = 0, overflow = 0;

        if (argc < 2U || argc > DSH_MAX_ARGS)
                return DSH_ERROR;
        for (i = 1U; i < argc; ++i) {
                if (dsh_s6_from_counted(&name, argv[i]) != 0 || !name.len)
                        return DSH_ERROR;
                for (j = 0U; j < name.len; ++j) {
                        ch = dsh_s6_get(&name,j);
                        if (!(ch >= 'A' && ch <= 'Z') && ch != '_' &&
                            !(j && ch >= '0' && ch <= '9'))
                                return DSH_ERROR;
                }
        }
        if (dsys_isatty(0) < 0) {
                ch = u_text_getpacked_fd(0,line.words,DSH_S6_MAX_WORDS);
                if (ch < 0)
                        return dsh_trap_collect() ? DSH_ERROR : 1;
                if (ch > (int)DSH_S6_MAX_CHARS) return 1;
                line.len = (unsigned int)ch;
        } else {
                dsh_s6_clear(&line);
                for (;;) {
                        ch = dsys_readchar(0);
                        if (ch < 0 || ch == 004) {
                                if (dsh_trap_collect()) return DSH_ERROR;
                                if ((ch != -2 && ch != 004) || !line.len)
                                        return 1;
                                status = 1;
                                break;
                        }
                        if (ch == '\r' || ch == '\n') break;
                        if (ch >= 'a' && ch <= 'z') ch -= 'a' - 'A';
                        if (ch >= 040 && ch <= 0137 && !overflow &&
                            dsh_s6_append(&line,ch) != 0) overflow = 1;
                }
                /* Drain oversized terminal lines, including their boundary. */
                if (overflow) return 1;
        }
        if (argc == 2U) {
                (void)dsh_s6_from_counted(&name,argv[1]);
                if (dsh_assign_var(st,&name,&line,0) != 0) return 1;
                return status;
        }
        pos = 0U;
        end = line.len;
        while (end && dsh_s6_get(&line,end-1U) == ' ') --end;
        for (i = 1U; i < argc; ++i) {
                (void)dsh_s6_from_counted(&name,argv[i]);
                dsh_s6_clear(&value);
                while (pos < end && dsh_s6_get(&line,pos) == ' ') ++pos;
                while (pos < end) {
                        ch = dsh_s6_get(&line,pos);
                        if (i+1U < argc && ch == ' ') break;
                        (void)dsh_s6_append(&value,ch);
                        ++pos;
                }
                /* A failed store cannot undo earlier successful stores. */
                if (dsh_assign_var(st,&name,&value,0) != 0) return 1;
        }
        return status;
}

static int
dsh_builtin_counted(struct dsh_state *st, unsigned int argc, kword_t **records,
    int builtin)
{
        struct dsh_s6 name;
        struct dsh_s6 value;
        struct dsh_s6 word;
        const struct dsh_s6 *v;
        /* Only the variable/alias operations need fixed objects. The
         * arena owns plain, bounded records for the whole evaluation. */
        const kword_t *arg = argc > 1U ? records[1] : 0;
        int i;
        unsigned int mask, code;
        int eq;

        switch (builtin) {
        case DSH_BI_BREAK:
        case DSH_BI_CONTINUE:
                code = 1U;
                if (argc > 2U || (argc == 2U && dsh_parse_uint(arg,0U,&code)) ||
                    code == 0U || code > dsh_loop_depth)
                        return 2;
                dsh_loop_request = builtin == DSH_BI_BREAK ? (int)code : -(int)code;
                return 0;
        case DSH_BI_RETURN:
        case DSH_BI_EXIT: {
                if (argc > 2U || (builtin == DSH_BI_RETURN && !st->call_depth))
                        return 2;
                code = st->status;
                if (argc == 2U && dsh_parse_uint(arg,0U,&code)!=0)
                        return 2;
                code &= 0377U;
                if (builtin == DSH_BI_RETURN) {
                        st->return_requested=1U;
                        st->return_status=code;
                        return (int)code;
                }
                st->exit_requested=1U;
                st->exit_status=code;
                return 0;
        }
        case DSH_BI_CD: {
                /* The kernel consumes the length-prefixed path directly. */
                if (argc != 2U || dsys_chdir(records[1]) != 0)
                        return 1;
                return 0;
        }
        case DSH_BI_SET: {
                int listed;

                if (argc == 2U)
                        goto assign;

                if (argc == 3U) {
                        if (dsh_s6_from_counted(&name, arg) ||
                            dsh_s6_from_counted(&value, records[2])) return DSH_ERROR;
                        return dsh_assign_var(st, &name, &value, 0) != 0;
                }
                if (argc != 1U)
                        return 2;
                for (i = 0U; i < (int)DSH_MAX_VARS; ++i) {
                        listed = dsh_var_at(st, i, &name,
                            &value);
                        if (listed < 0)
                                return 1;
                        if (listed == 0)
                                continue;
                        if (u_put_s6(1,(const kword_t *)&name) != 0 ||
                            u_putc(1, '=') != 0 ||
                            u_put_s6(1,(const kword_t *)&value) != 0 ||
                            u_crlf(1) != 0)
                                return 1;
                }
                return 0;
        }
        case DSH_BI_UNSET:
                if (argc != 2U || dsh_s6_from_counted(&name,arg)) return 2;
                return dsh_unset_var(st,&name)!=0;
        case DSH_BI_EXPORT: {
                if (argc != 2U)
                        return 2;
assign:
                if (dsh_s6_from_counted(&word,arg)) return DSH_ERROR;
                eq = dsh_find_equal(&word);
                if (eq >= 0) {
                        if(builtin==DSH_BI_SET && eq==0)return 2;
                        return dsh_assign_pair(st,&word,(unsigned int)eq,
                            builtin==DSH_BI_EXPORT);
                }
                if (builtin==DSH_BI_SET)
                        return 2;
                v = dsh_var_get(st, &word);
                dsh_s6_clear(&value);
                if (v != 0)
                        (void)dsh_s6_copy(&value, v);
                return dsh_assign_var(st, &word, &value, 1) != 0;
        }
        case DSH_BI_UMASK: {
                if (argc == 1U) {
                        int old = dsys_umask(0U);
                        if (old < 0)
                                return 1;
                        (void)dsys_umask((unsigned int)old);
                        return u_put_octal(1, (kword_t)old, 3U) != 0 ||
                            u_crlf(1) != 0;
                }
                if (argc != 2U || dsh_parse_octal(arg, &mask) != 0)
                        return 2;
                return dsys_umask(mask & 0777U) < 0;
        }
        case DSH_BI_SHIFT: {
                unsigned int count;

                if (argc > 2U)
                        return 2;
                count = 1U;
                if (argc == 2U && dsh_parse_uint(arg, 0U, &count) != 0)
                        return 2;
                if (count > st->argc)
                        return 1;
                if (count != 0U) {
                        st->counted_args += count;
                        st->argc -= count;
                }
                return 0;
        }
        case DSH_BI_JOBS:
                return dsh_builtin_jobs(st, argc);
        case DSH_BI_WAIT:
        case DSH_BI_FG:
        case DSH_BI_BG:
                return dsh_builtin_job_control(st,argc,arg,builtin);
        case DSH_BI_ALIAS: {
                if (argc == 1U) {
                        for (i = 0U; i < (int)DSH_MAX_ALIASES; ++i)
                                if (st->aliases[i]) {
                                        kword_t *pair = (kword_t *)st->aliases[i];
                                        (void)u_put_s6(1,pair);
                                        (void)u_putc(1, '=');
                                        (void)u_put_s6(1,dsh_alias_value(pair));
                                        (void)u_crlf(1);
                                }
                        return 0;
                }
                if (argc != 2U || dsh_s6_from_counted(&word,arg) || (eq = dsh_find_equal(&word)) <= 0)
                        return 2;
                if (dsh_split_assignment(&word, (unsigned int)eq,
                    &name, &value) != 0)
                        return 2;
                i = dsh_alias_find(st, (const kword_t *)&name);
                if (i == DSH_MAX_ALIASES) {
                        for (i = 0U; i < (int)DSH_MAX_ALIASES; ++i)
                                if (st->aliases[i] == 0)
                                        break;
                        if (i == DSH_MAX_ALIASES)
                                return 1;
                        st->aliases[i] = (struct dsh_alias *)dsh_heap_alloc(
                            DSH_ALIAS_PAIR_WORDS);
                        if (st->aliases[i] == 0)
                                return 1;
                }
                {
                        kword_t *pair = (kword_t *)st->aliases[i];
                        int n = dsh_record_copy((const kword_t *)&name, pair);
                        (void)dsh_record_copy((const kword_t *)&value, pair + n);
                }
                return 0;
        }
        case DSH_BI_UNALIAS: {
                if (argc != 2U)
                        return 2;
                i = dsh_alias_find(st, arg);
                if (i != DSH_MAX_ALIASES) {
                        dsh_heap_free((kword_t *)st->aliases[i]);
                        st->aliases[i] = 0;
                }
                return 0;
        }
        default: return -1;
        }
}

static int
dsh_execute_file_with_script(struct dsh_state *st, kword_t *path,
    struct dsh_script *script)
{
        struct u_text_reader reader;
        unsigned int need_more;
        int fd;
        int n;
        int rc;
        int status;

        fd = dsh_fd_open(path, SYS_O_RDONLY);
        if (fd < 0)
                return dsh_fd_status(st, 1);
        /* fd is nonnegative and reader is a live local object. */
        (void)u_text_open_fd(&reader, fd);
        dsh_script_init(script);
        rc = 0;
        status = 0;
        for (;;) {
                /* Feed copies the line into the token arena before any
                 * evaluation. Nested SOURCE may reuse this input scratch. */
                n = dsh_read_line(&reader);
                if (n == U_TEXT_EOF)
                        break;
                if (n < 0) {
                        rc = dsh_trap_collect() ? DSH_ERROR : 1;
                        break;
                }
                need_more = 0U;
                rc = dsh_script_feed(st, script, &dsh_input_line, &status,
                    &need_more);
                if (rc != DSH_OK) {
                        rc = DSH_ERROR;
                        break;
                }
                st->status = (unsigned int)status;
                if (st->exit_requested)
                        break;
        }
        if (rc == 0 && !st->exit_requested) {
                /* A completed script has no pending tokens. Its last
                 * command status must survive EOF, including SOURCE. */
                if (script->ntokens != 0U &&
                    dsh_script_finish(st, script, &status) != DSH_OK)
                        rc = DSH_ERROR;
                else
                        rc = status;
        }
        dsh_script_init(script);
        if (dsh_fd_close(reader.fd) != 0 && rc == 0)
                rc = DSH_ERROR;
        return rc;
}

static int
dsh_execute_file_outer(struct dsh_state *st, kword_t *path)
{
        struct dsh_script script = DSH_SCRIPT_INIT;

        return dsh_execute_file_with_script(st, path, &script);
}

static int
dsh_execute_counted_file(struct dsh_state *st, kword_t *path)
{
        /* Parsing is complete before evaluation starts, so an executing
         * script's token arena is free while SOURCE runs.  Reuse that arena
         * for nested SOURCE calls rather than stacking another 32-token
         * workspace on the PDP-6's fixed 02000-word user stack. */
        if (dsh_script_workspace != 0)
                return dsh_execute_file_with_script(st, path,
                    dsh_script_workspace);
        return dsh_execute_file_outer(st, path);
}

int
dsh_execute_file(struct dsh_state *st, const struct dsh_s6 *path)
{
        if (dsh_s6_pack(path, dsh_path_record, U_PATH_WORDS) != 0)
                return 1;
        return dsh_execute_counted_file(st, dsh_path_record);
}

void
dsh_script_workspace_set(struct dsh_script *script)
{
        dsh_script_workspace = script;
}

/* Append a plain counted record. Both ordinary commands and private
 * DSH workers use the same argument representation. */
static int
dsh_append_record(kword_t *block, unsigned int limit, unsigned int *used,
    const kword_t *record)
{
        int n;

        /* Records are already validated, plain counted SIXBIT values;
         * the shared native copy uses BLT rather than a C word loop. */
        n = (int)*used + (int)dsh_record_words(record);
        if (n > (int)DSH_RUN_WORDS) return -1;
        if (n <= (int)limit)
                (void)dsh_record_copy(record, block + *used);
        *used = n;
        return 0;
}

/* The RUN wire limit must also fit the libc counted argument extent. */
typedef char dsh_run_env_bound_v89[
    SYS_RUN_ARG_MAX_CHARS <= (U_ARG_WORDS - 1U)*6U ? 1 : -1];

/* Append NAME=VALUE directly from the compact variable payload. The
 * packed value is shifted into the name's final word; zero padding is
 * canonical in dsh_var_pdp6.s. Do not shift by a full machine word. */
static int
dsh_append_env_record(kword_t *block, unsigned int limit, unsigned int *used,
    const struct dsh_var *var)
{
        int nl, vl, len, words;
        const kword_t *src;

        nl = (int)((var->meta >> DSH_VAR_NAME_SHIFT) &
            DSH_VAR_LENGTH_MASK);
        vl = (int)((var->meta >> DSH_VAR_VALUE_SHIFT) &
            DSH_VAR_LENGTH_MASK);
        len = nl + 1 + vl;
        src = DSH_VAR_PAYLOAD(var);
        if (nl > (int)DSH_S6_MAX_CHARS || vl > (int)DSH_S6_MAX_CHARS ||
            len > (int)SYS_RUN_ARG_MAX_CHARS ||
            !src)
                return -1;
        words = (int)*used + 1 + (len + 5) / 6;
        if (words > (int)DSH_RUN_WORDS)
                return -1;
        if (words <= (int)limit) {
                block[*used] = len;
                (void)u_s6_join(block + *used + 1U, src, nl,
                    '=' - 040, src + ((int)nl + 5) / 6, vl);
        }
        *used = words;
        return 0;
}

static int
dsh_build_run(kword_t *block, unsigned int limit, struct dsh_state *st, const struct dsh_s6 *path,
    unsigned int argc, kword_t **counted, int infd, int outfd,
    unsigned int fdmask, unsigned int pgrp_mode, unsigned int pgrp)
{
        struct sys_run_v2 *run;
        unsigned int used;
        int envc;
        int i;

        used = pgrp_mode == DSH_REPLACE ? SYS_EXEC_V1_FIXED_WORDS :
            SYS_RUN_V2_FIXED_WORDS;
        /* Paths are canonical bounded SIXBIT objects, just like argv. */
        if (path->len > DSH_S6_MAX_CHARS ||
            dsh_append_record(block, limit, &used, (const kword_t *)path) != 0)
                return -1;
        for (i = 0; i < (int)argc; ++i)
                if (dsh_append_record(block, limit, &used, counted[i]) != 0)
                        return -1;
        envc = 0U;
        for (i = 0; i < (int)DSH_MAX_VARS; ++i) {
                if ((st->vars[i].meta & DSH_VAR_EXPORTED) == 0UL)
                        continue;
                if (dsh_append_env_record(block, limit, &used,
                    &st->vars[i]) != 0)
                        return -1;
                ++envc;
        }
        /* Both launch ABIs use the same counted path/argv/env stream.
         * EXEC needs neither a process-group request nor fd mappings. */
        if (pgrp_mode == DSH_REPLACE) {
                if (used <= limit) {
                        block[0] = SYS_RUN_HEADER(SYS_EXEC_VERSION_2, used);
                        block[1] = SYS_EXEC_V2_ARGC(argc, dsh_owned_fds & SYS_EXEC_V2_FD_MASK);
                        block[2] = envc;
                }
                return (int)used;
        }
        /* Count and fill from one presence snapshot. Omitted maps leave
         * the corresponding child standard descriptor absent. */
        i = (fdmask & 1U) + ((fdmask >> 1U) & 1U) + (fdmask >> 2U);
        if (used + (unsigned int)i > DSH_RUN_WORDS)
                return -1;
        if (used + (unsigned int)i > limit)
                return (int)(used + (unsigned int)i);
        if (fdmask & 1U)
                block[used++] = SYS_RUN_FD_MAP(0U, (unsigned int)infd);
        if (fdmask & 2U)
                block[used++] = SYS_RUN_FD_MAP(1U, (unsigned int)outfd);
        if (fdmask & 4U)
                block[used++] = SYS_RUN_FD_MAP(2U, 2U);
        run = (struct sys_run_v2 *)block;
        run->version_words = SYS_RUN_HEADER(SYS_RUN_VERSION_2, used);
        run->flags = pgrp_mode;
        run->pgrp = (kword_t)pgrp;
        run->fdmap_count = (unsigned int)i;
        run->argc = argc;
        run->envc = envc;
        return (int)used;
}


/* Namespace presence is the same stopping rule used after failed RUN.
 * Lookup reports the candidate, not an assertion that its DXR is valid. */
static int
dsh_path_exists(const struct dsh_s6 *path)
{
        struct vfs_stat statbuf;

        return dsh_s6_pack(path, dsh_path_record, U_PATH_WORDS) == 0 &&
            dsys_stat(dsh_path_record, &statbuf) == 0;
}

static int
dsh_query_path(const struct dsh_s6 *path)
{
        if (!dsh_path_exists(path))
                return DSH_NOT_FOUND;
        return dsh_s6_put(1, path) != 0 || u_crlf(1) != 0;
}

static int
dsh_launch_path(struct dsh_state *st, const struct dsh_s6 *path,
    unsigned int argc, kword_t **counted, int infd, int outfd,
    unsigned int pgrp_mode, unsigned int pgrp, int *pidp)
{
        kword_t *block;
        int words, pid;
        unsigned int fdmask = 7U;

        /* Explicit redirections are live private descriptors. Only the
         * inherited standard slots can be absent. Probe them once, not
         * again when the counted request needs a larger allocation. */
        if (pgrp_mode != DSH_REPLACE) {
                if (infd == 0 && dsys_dup2(0, 0) < 0)
                        fdmask &= ~1U;
                if (outfd == 1 && dsys_dup2(1, 1) < 0)
                        fdmask &= ~2U;
                if (dsys_dup2(2, 2) < 0)
                        fdmask &= ~4U;
        }


        /* Pack into the short scratch in one pass. Once the running
         * length exceeds its capacity, the builder only counts. The
         * partial block is never submitted. A wide request is then
         * packed exactly once into the full-sized allocation. */
        block = dsh_run_block;
        words = dsh_build_run(block, DSH_RUN_LOCAL_WORDS, st, path,
            argc, counted, infd, outfd, fdmask, pgrp_mode, pgrp);
        if (words < 0)
                return DSH_ERROR;
        if ((unsigned int)words > DSH_RUN_LOCAL_WORDS) {
                block = dsh_heap_alloc((unsigned int)words);
                if (block == 0)
                        return DSH_ERROR;
                if (dsh_build_run(block, (unsigned int)words, st, path,
                    argc, counted, infd, outfd, fdmask, pgrp_mode, pgrp) != words) {
                        dsh_heap_free(block);
                        return DSH_ERROR;
                }
        }
        /* RUN returns a PID. Successful EXEC never returns to this image. */
        if (pgrp_mode == DSH_REPLACE)
                pid = dsys_exec((struct sys_exec_v1 *)block);
        else
                pid = dsys_run((struct sys_run_v2 *)block);
        if (block != dsh_run_block)
                dsh_heap_free(block);
        if (pgrp_mode == DSH_REPLACE || pid < 0) {
                /* RUN/EXEC deliberately has one compact failure return.  Preserve
                 * the shell's 127=not-found / 126=found-but-not-runnable
                 * distinction by checking namespace existence only on this
                 * slow failure path. */
                if (dsh_path_exists(path))
                        return 126;
                return DSH_NOT_FOUND;
        }
        if (pidp != 0)
                *pidp = pid;
        return 0;
}

static int
dsh_make_path(struct dsh_s6 *out, const struct dsh_s6 *dirs,
    unsigned int first, unsigned int last, const struct dsh_s6 *cmd)
{
        if (dsh_copy_range(out, dirs, first, last) != 0)
                return -1;
        if (out->len != 0U && dsh_s6_get(out, out->len - 1U) != '/' &&
            dsh_s6_append(out, '/') != 0)
                return -1;
        return dsh_s6_append_s6(out,cmd);
}

static const struct dsh_s6 *
dsh_path_value(const struct dsh_state *st)
{
        /* Canonical SIXBIT PATH, zero-filled fixed object. */
        static const struct dsh_s6 name={4U,{0604164500000UL}};
        return dsh_var_get(st, &name);
}

static int
dsh_launch_path_search(struct dsh_state *st, const struct dsh_s6 *pval,
    unsigned int argc, kword_t **argv, const struct dsh_s6 *name, int infd, int outfd,
    unsigned int pgrp_mode, unsigned int pgrp, int *pidp)
{
        struct dsh_s6 path;
        int i;
        int start;
        int rc;

        start = 0U;
        for (i = 0U; i <= (int)pval->len; ++i) {
                if (i != (int)pval->len && dsh_s6_get(pval, i) != ':')
                        continue;
                if (dsh_make_path(&path, pval, start, i, name) != 0)
                        return DSH_ERROR;
                rc = argc == 0U ? dsh_query_path(&path) :
                    dsh_launch_path(st, &path, argc, argv, infd, outfd,
                    pgrp_mode, pgrp, pidp);
                if (rc != DSH_NOT_FOUND)
                        return rc;
                start = i + 1U;
        }
        return DSH_NOT_FOUND;
}

static int
dsh_launch_external(struct dsh_state *st, unsigned int argc,
    kword_t **argv, const struct dsh_s6 *name, int infd, int outfd, unsigned int pgrp_mode,
    unsigned int pgrp, int *pidp)
{
        const struct dsh_s6 *pval;
        int i;
        int rc;

        for (i = 0U; i < (int)name->len; ++i)
                if (dsh_s6_get(name, i) == '/') {
                        rc = argc == 0U ? dsh_query_path(name) :
                            dsh_launch_path(st, name, argc, argv,
                            infd, outfd, pgrp_mode, pgrp, pidp);
                        return rc;
                }
        pval = dsh_path_value(st);
        if (pval == 0)
                return DSH_NOT_FOUND;
        rc = dsh_launch_path_search(st, pval, argc, argv, name, infd, outfd,
            pgrp_mode, pgrp, pidp);
        return rc;
}

/* WHENCE and COMMAND -V inspect one name using the ordinary resolution
 * order, including the single alias preprocessing step. No RUN or WAIT. */
static int
dsh_whence(struct dsh_state *st, unsigned int argc, kword_t **argv)
{
        struct dsh_s6 name;
        const struct dsh_function_store *fn;
        unsigned int i;
        int builtin;
        const char *kind;

        if (argc != 2U || dsh_s6_from_counted(&name, argv[1]) != 0 ||
            name.len == 0U)
                return DSH_ERROR;
        builtin = dsh_builtin_id(&name);
        if (builtin != DSH_BI_ALIAS) {
                i = dsh_alias_find(st, argv[1]);
                if (i != DSH_MAX_ALIASES)
                        return u_puts(1, "ALIAS ") != 0 ||
                            u_put_s6(1, dsh_alias_value((kword_t *)st->aliases[i])) != 0 ||
                            u_crlf(1) != 0;
        }
        if (builtin != DSH_BI_NONE)
                kind = "BUILTIN ";
        else {
                fn = dsh_find_function(&name);
                if (fn == 0 || fn->name == 0)
                        /* argc zero selects lookup rather than launch. */
                        return dsh_launch_external(st, 0U, 0, &name, 0, 1,
                            SYS_RUN_PGRP_INHERIT, 0U, 0);
                kind = "FUNCTION ";
        }
        return u_puts(1, kind) != 0 || dsh_s6_put(1, &name) != 0 ||
            u_crlf(1) != 0;
}

/* TTY mode changes must occur while the shell still owns foreground.
 * A noninteractive worker must not seize its parent's foreground TTY. */
static void
dsh_tty_give(struct dsh_state *st, unsigned int pgrp, unsigned int mode)
{
        (void)dsys_procctl(SYS_PROCCTL_TTY_SETMODE, mode);
        if (st->tty_attached)
                (void)dsys_procctl(SYS_PROCCTL_TTY_SETFG, pgrp);
}

static void
dsh_tty_take(struct dsh_state *st)
{
        if (st->tty_attached)
                (void)dsys_procctl(SYS_PROCCTL_TTY_SETFG, st->shell_pgrp);
        if (st->interactive)
                (void)dsys_procctl(SYS_PROCCTL_TTY_SETMODE, dsh_trap_mode(dsh_trap_mask));
}

static unsigned int
dsh_tty_mode(void)
{
        int mode;

        mode = dsys_procctl(SYS_PROCCTL_TTY_GETMODE, 0U);
        return mode < 0 ? DSH_JOB_TTY_NONE : (unsigned int)mode & 07U;
}

/* Replace this image, preserving identity and installed standard FDs.
 * The kernel closes our private descriptors only after commit. On any
 * ordinary failure the normal builtin unwind still owns all descriptors. */
static int
dsh_exec_replace(struct dsh_state *st, unsigned int argc, kword_t **argv,
    struct dsh_s6 *name)
{
        unsigned int mode = DSH_JOB_TTY_NONE;
        int rc;

        if (argc < 2U || dsh_s6_from_counted(name, argv[1]) != 0)
                return DSH_ERROR;
        ++argv;
        --argc;
        if (dsh_s6_eq_text(name, "--")) {
                if (--argc == 0U || dsh_s6_from_counted(name, *++argv) != 0)
                        return DSH_ERROR;
        } else if (name->len != 0U && dsh_s6_get(name, 0U) == '-')
                return DSH_ERROR;
        if (name->len == 0U)
                return DSH_ERROR;
        if (st->interactive) {
                mode = dsh_tty_mode();
                if (mode == DSH_JOB_TTY_NONE ||
                    dsys_procctl(SYS_PROCCTL_TTY_SETMODE, SYS_TTY_MODE_COOKED) !=
                    (int)SYS_TTY_MODE_COOKED)
                        return DSH_ERROR;
        }
        rc = dsh_launch_external(st, argc, argv, name, 0, 1,
            DSH_REPLACE, 0U, 0);
        if (mode != DSH_JOB_TTY_NONE &&
            dsys_procctl(SYS_PROCCTL_TTY_SETMODE, mode) != (int)mode)
                return DSH_ERROR;
        return rc;
}

static int
dsh_run_external(struct dsh_state *st, unsigned int argc,
    kword_t **argv, const struct dsh_s6 *name, int infd, int outfd)
{
        kword_t status;
        unsigned int tty_mode;
        unsigned int kind;
        int pid;
        int rc;

        rc = dsh_launch_external(st, argc, argv, name, infd, outfd,
            dsh_pipeline_worker_active ? SYS_RUN_PGRP_INHERIT : SYS_RUN_PGRP_NEW, 0U, &pid);
        if (rc != 0)
                return rc;
        if (st->interactive)
                dsh_tty_give(st, (unsigned int)pid, SYS_TTY_MODE_COOKED);
        for (;;) {
                rc = dsys_wait((unsigned int)pid, &status, 0U);
                if (dsh_pipeline_worker_active && rc == pid &&
                    SYS_WAIT_STATUS_KIND(status) != SYS_WAIT_EXITED) continue;
                if (rc >= 0 || !dsh_trap_collect()) break;
                /* Retain an interrupted foreground child. If no slot or
                 * memory is available, defer the handler until completion. */
                if (dsh_job_store(st, (unsigned int)pid, (unsigned int)pid,
                    1U, 0U, DSH_JOB_RUNNING,
                    st->interactive ? dsh_tty_mode() : DSH_JOB_TTY_NONE,
                    name) >= 0)
                        break;
        }
        tty_mode = DSH_JOB_TTY_NONE;
        if (rc == pid && st->tty_attached)
                tty_mode = dsh_tty_mode();
        if (st->interactive)
                dsh_tty_take(st);
        if (rc != pid)
                return DSH_ERROR;
        kind = SYS_WAIT_STATUS_KIND(status);
        if (kind == SYS_WAIT_EXITED)
                return (int)SYS_WAIT_STATUS_VALUE(status);
        if (kind == SYS_WAIT_STOPPED) {
                if (dsh_job_store(st, (unsigned int)pid, (unsigned int)pid,
                    1U, 0U, DSH_JOB_STOPPED, tty_mode, name) < 0)
                        return DSH_ERROR;
                return 1;
        }
        return DSH_ERROR;
}





/* Match the deliberately small DSH wildcard language.  A quote-mask bit
 * suppresses wildcard meaning for the corresponding pattern character. */
/* Range offsets remain in the original pattern and quotation mask.
 * All lengths are bounded by DSH_S6_MAX_CHARS. */
static int
dsh_wild_match(const struct dsh_s6 *value, const struct dsh_s6 *pattern,
    const struct dsh_mask *quote_mask, int first, int last)
{
        int vi=0, pi=first, star=-1, retry=0;
        int pc;

        while (vi < (int)value->len) {
                if (pi < last) {
                        pc = dsh_s6_get(pattern, pi);
                        if (pc == '*' && !dsh_mask_test(quote_mask, pi)) {
                                star = pi++;
                                retry = vi;
                                continue;
                        }
                        if ((pc == '?' && !dsh_mask_test(quote_mask, pi)) ||
                            pc == dsh_s6_get(value, vi)) {
                                ++pi;
                                ++vi;
                                continue;
                        }
                }
                if (star < 0)
                        return 0;
                pi = star + 1;
                vi = ++retry;
        }
        while (pi < last && dsh_s6_get(pattern, pi) == '*' &&
            !dsh_mask_test(quote_mask, pi))
                ++pi;
        return pi == last;
}

#define DSH_ARGV_LOCAL_WORDS 24U
struct dsh_argv {
        kword_t *data;
        int used, capacity, argc;
        kword_t *index[DSH_MAX_ARGS];
        kword_t local[DSH_ARGV_LOCAL_WORDS];
};

static void
dsh_argv_init(struct dsh_argv *v)
{
        /* Insert/alias expansion initialize every live index before
         * store can grow the arena. Unused slots need no initialization. */
        v->data = v->local;
        v->used = v->argc = 0U;
        v->capacity = DSH_ARGV_LOCAL_WORDS;
}

/* Native arena helpers depend on these word offsets and capacities. */
typedef char dsh_argv_native_layout_v87[
    DSH_MAX_ARGS==24U && DSH_ARGV_LOCAL_WORDS==24U &&
    offsetof(struct dsh_argv,data)==0U &&
    offsetof(struct dsh_argv,used)==sizeof(kword_t) &&
    offsetof(struct dsh_argv,capacity)==2U*sizeof(kword_t) &&
    offsetof(struct dsh_argv,argc)==3U*sizeof(kword_t) &&
    offsetof(struct dsh_argv,index)==4U*sizeof(kword_t) &&
    offsetof(struct dsh_argv,local)==28U*sizeof(kword_t) &&
    sizeof(struct dsh_argv)==52U*sizeof(kword_t) ? 1 : -1];
extern int dsh_argv_insert(struct dsh_argv *, int, const struct dsh_s6 *);
extern void dsh_argv_erase(struct dsh_argv *, int);
/* Return the count of inserted unquoted alias words, zero for no
 * alias, or -1 on failure. Original masks remain in their own slots. */
static int
dsh_alias_expand(struct dsh_state *st, struct dsh_argv *v)
{
        const kword_t *value;
        struct dsh_s6 word;
        int i,p;

        if (v->argc == 0U)
                return 0;
        value=v->index[0];
        if (value[0]==5U && (value[1]>>6U)==04154514163UL)
                return 0;
        i = dsh_alias_find(st, value);
        if (i == DSH_MAX_ALIASES)
                return 0;
        value = dsh_alias_value((kword_t *)st->aliases[i]);
        dsh_argv_erase(v,0U);
        i=p=0U;
        while(p<(int)value[0]) {
                dsh_s6_clear(&word);
                while(p<(int)value[0]) {
                        int ch=dsh_record_get(value,p++);
                        if(ch==' ')break;
                        if(dsh_s6_append(&word,ch)!=0)return -1;
                }
                if(!word.len)continue;
                if(dsh_argv_insert(v,i,&word)!=0)return -1;
                ++i;
        }
        return i?i:-1;
}

static int
dsh_has_wild(const kword_t *s, const struct dsh_mask *quote_mask)
{
        unsigned int i;
        int ch;

        for (i = 0U; i < DSH_RECORD_LEN(s); ++i) {
                ch = dsh_record_get(s,i);
                if ((ch == '*' || ch == '?') &&
                    !dsh_mask_test(quote_mask, i))
                        return 1;
        }
        return 0;
}

static int
dsh_path_join(struct dsh_s6 *out, const struct dsh_s6 *prefix,
    const struct dsh_s6 *name)
{
        if (out != prefix)
                *out = *prefix;
        if (prefix->len != 0U &&
            !(prefix->len == 1U && dsh_s6_get(prefix, 0U) == '/') &&
            dsh_s6_append(out, '/') != 0)
                return -1;
        return dsh_s6_append_s6(out,name);
}

/* All these views fit the existing transient object. DIRREAD supplies
 * a plain counted name at offset zero on the native target. */
typedef char dsh_glob_scratch_bound_v99[
    sizeof(union dsh_transient_v43)==DSH_RUN_LOCAL_WORDS*sizeof(kword_t) &&
    sizeof(struct dsh_glob_scratch_v99)<=DSH_RUN_LOCAL_WORDS*sizeof(kword_t) &&
    sizeof(struct vfs_dirent)<=U_PATH_WORDS*sizeof(kword_t) &&
    offsetof(struct vfs_dirent,name)==0U &&
    offsetof(struct vfs_name,chars)==0U &&
    offsetof(struct vfs_name,words)==sizeof(kword_t) ? 1 : -1];

/* The walker never evaluates a shell command. Only dir, indices and fd
 * survive recursion; copy the incoming prefix before touching scratch.
 * The syscall consumes path and output buffers synchronously, and each
 * parent obtains a fresh dirent on its next iteration. */
static int
dsh_glob_walk(const struct dsh_s6 *pattern, const struct dsh_mask *quote_mask,
    int pos, const struct dsh_s6 *prefix, int saw_wild,
    struct dsh_argv *out, unsigned int *countp)
{
        struct dsh_s6 *name = &dsh_transient_v43.glob.item.pair.name;
        struct dsh_s6 *next = &dsh_transient_v43.glob.item.pair.next;
        struct dsh_s6 dir;
        struct vfs_stat *stbuf = &dsh_transient_v43.glob.item.stat;
        kword_t *record = dsh_transient_v43.glob.io.path;
        struct vfs_dirent *ent = &dsh_transient_v43.glob.io.ent;
        int first, i;
        int wildcard;
        int fd;
        int rc;

        dir = *prefix;
        prefix = &dir;
next_component:
        while (pos < (int)pattern->len && dsh_s6_get(pattern, pos) == '/')
                ++pos;
        if (pos >= (int)pattern->len) {
                if (saw_wild) {
                        if (dsh_s6_pack(prefix, record, U_PATH_WORDS) != 0 ||
                            dsys_stat(record, stbuf) != 0)
                                return 0;
                }
                if (dsh_argv_insert(out, *countp, prefix) != 0)
                        return -1;
                ++*countp;
                return 0;
        }

        first=pos;
        wildcard=0;
        while (pos < (int)pattern->len) {
                int ch=dsh_s6_get(pattern,pos);
                if(ch=='/')break;
                if((ch=='*' || ch=='?') && !dsh_mask_test(quote_mask,pos))
                        wildcard=1;
                ++pos;
        }
        if (!wildcard) {
                if (dir.len && !(dir.len==1U && dsh_s6_get(&dir,0U)=='/') &&
                    dsh_s6_append(&dir,'/')!=0)
                        return -1;
                for (i=first;i<pos;++i)
                        if(dsh_s6_append(&dir,dsh_s6_get(pattern,i))!=0)
                                return -1;
                goto next_component;
        }

        if (prefix->len == 0U) {
                record[0]=1U;
                record[1]=016UL<<30; /* counted SIXBIT dot */
        } else if (dsh_s6_pack(prefix, record, U_PATH_WORDS) != 0)
                return 0;
        fd = dsh_fd_open(record, SYS_O_RDONLY);
        if (fd < 0)
                return 0;
        for (;;) {
                rc = dsys_dirread(fd, ent);
                if (rc <= 0)
                        break;
                if (ent->name.chars > VFS_NAME_MAX_CHARS)
                        continue;
                if (dsh_s6_from_counted(name,record)!=0)
                        continue;
                if (!dsh_wild_match(name, pattern, quote_mask, first, pos))
                        continue;
                if (dsh_path_join(next, prefix, name) != 0 ||
                    dsh_glob_walk(pattern, quote_mask, pos, next, 1,
                    out, countp) != 0) {
                        (void)dsh_fd_close(fd);
                        return -1;
                }
        }
        (void)dsh_fd_close(fd);
        return 0;
}

static int
dsh_glob_argv(struct dsh_argv *v, const struct dsh_mask *quote_masks, int inserted)
{
        struct dsh_s6 pattern, prefix;
        int i,original;
        const struct dsh_mask *mask;
        unsigned int j,pos,matches;

        original = v->argc;
        /* Drop only the original command mask when an alias replaced it.
         * Inserted words have no quoting; dsh_mask_test accepts null. */
        if (inserted) ++quote_masks;
        pos = 0U;
        for (i = 0U; i < original; ++i) {
                mask = i < inserted ? 0 : quote_masks++;
                if (!dsh_has_wild(v->index[pos],mask)) {
                        ++pos;
                        continue;
                }
                (void)dsh_s6_from_counted(&pattern,v->index[pos]);
                dsh_argv_erase(v, pos);
                dsh_s6_clear(&prefix);
                j = 0U;
                if (pattern.len != 0U && dsh_s6_get(&pattern, 0U) == '/') {
                        if (dsh_s6_append(&prefix, '/') != 0)
                                return -1;
                        j = 1U;
                }
                matches = pos;
                if (dsh_glob_walk(&pattern, mask, j, &prefix, 0,
                    v, &pos) != 0)
                        return -1;
                if (pos == matches) {
                        if (dsh_argv_insert(v, pos, &pattern) != 0)
                                return -1;
                        ++pos;
                }
        }
        return 0;
}

/* -1 means unchanged, -2 means originally closed. The save slot is
 * published only after DUP2 successfully changes its target. A refused
 * restore leaves the original saved descriptor owned until process exit. */
static void
dsh_builtin_fd_restore(int saved, int fd)
{
        if (saved == -2) {
                if (dsys_close(fd) != 0)
                        dsh_owned_fds |= DSH_FD_BROKEN;
        } else if (saved >= 0) {
                if (dsys_dup2(saved, fd) < 0)
                        dsh_owned_fds |= DSH_FD_BROKEN;
                else
                        (void)dsh_fd_close(saved);
        }
}

static int
dsh_builtin_fd_set(int source, int target, int *save)
{
        int saved;

        if (source == target)
                return 0;
        if (dsys_dup2(target, target) < 0)
                saved = -2;
        else {
                saved = dsh_fd_dup(target);
                if (saved < 0)
                        return -1;
        }
        if (dsys_dup2(source, target) < 0) {
                if (saved >= 0)
                        (void)dsh_fd_close(saved);
                return -1;
        }
        *save = saved;
        return 0;
}

/* Redirections may carry all four mask lanes. The path scratch fits
 * the complete tagged record; substitution has no mask lanes and its
 * caller checks that before using the smaller local destination. */
typedef char dsh_path_record_bound_v94[
    U_PATH_WORDS >= 1U + DSH_S6_MAX_WORDS + 4U ? 1 : -1];

/* Convert a trusted packed token to plain counted syscall format.
 * Trailing mask words are outside the resulting counted payload. */
static void
dsh_plain_record(const kword_t *record, kword_t *dst)
{
        (void)dsh_record_copy(record, dst);
        dst[0] = DSH_RECORD_LEN(record);
}

/* Pipeline provenance remains part of the V140 worker wire contract.
 * Regular-file sharing is now explicit, not inferred from that mask. */
static unsigned int dsh_pipe_mask;

/* A valid document fits the native eight-word ring; synchronous prefill
 * cannot block waiting for a reader. Validate opaque worker input too. */
static int
dsh_here_valid(const kword_t *record)
{
        unsigned int n=DSH_RECORD_LEN(record),i=0U,k;
        if (!DSH_RECORD_QUOTED(record) || (record[0]>>DSH_RECORD_MASK_SHIFT) ||
            n>6U*DSH_HERE_WORDS || n%6U) return 0;
        n/=6U;
        while (i<n) {
                kword_t h=record[1U+i];
                if ((h>>30U)!=1UL || (h&0777777UL)>42UL || (h&((kword_t)07777UL<<18U))) return 0;
                k=1U+((unsigned int)(h&0777777UL)+5U)/6U;
                if (k>n-i) return 0;
                i+=k;
        }
        return 1;
}

/* One save per destination, even when it is replaced more than once. */
static int
dsh_redirect_fd(int source,int target,int *save)
{
        if (*save == -1) return dsh_builtin_fd_set(source,target,save);
        return dsys_dup2(source,target) < 0 ? -1 : 0;
}

static void
dsh_redirect_restore(const int *saved)
{
        int i;
        (void)u_text_sink_flush();
        for (i=2;i>=0;--i) dsh_builtin_fd_restore(saved[i],i);
}

static int
dsh_redirect_one(const kword_t *record,int *saved)
{
        int type=DSH_RECORD_TYPE(record),target,fd,rc;
        unsigned int flags;
        if (type==DSH_T_HERE) {
                kword_t pair;
                int rd,wr;
                if (!dsh_here_valid(record)) return -1;
                pair=dsh_fd_pipe();
                if (pair==(kword_t)-1) return -1;
                rd=(int)(pair>>18U); wr=(int)(pair&0777777UL);
                rc=u_write_words_all(wr,record+1U,DSH_RECORD_LEN(record)/6U);
                if (dsh_fd_close(wr)!=0) rc=-1;
                if (!rc) rc=dsh_redirect_fd(rd,0,&saved[0]);
                if (!rc) dsh_pipe_mask |= 1U;
                if (dsh_fd_close(rd)!=0) rc=-1;
                return rc;
        }
        target = type == DSH_T_REDIR_IN ? 0 :
            (type == DSH_T_ERR_OUT || type == DSH_T_ERR_APPEND || type == DSH_T_ERR_DUP) ? 2 : 1;
        if (DSH_IS_DUP(type)) {
                int source=3-target;
                if (dsys_dup2(source,source|SYS_DUP2_SHARE_CURSOR)<0)
                        return -2;
                rc=dsh_redirect_fd(source,target,&saved[target]);
                if (!rc) {
                        dsh_pipe_mask &= ~(1U<<target);
                        if (dsh_pipe_mask & (1U<<source)) dsh_pipe_mask |= 1U<<target;
                }
                return rc;
        }
        flags = target == 0 ? SYS_O_RDONLY : SYS_O_WRONLY | SYS_O_CREAT |
            ((type == DSH_T_APPEND || type == DSH_T_ERR_APPEND) ? SYS_O_APPEND : SYS_O_TRUNC);
        dsh_plain_record(record,dsh_path_record);
        fd=dsh_fd_open(dsh_path_record,flags);
        if (fd<0) return -1;
        if (dsys_dup2(fd,fd|SYS_DUP2_SHARE_CURSOR)<0) rc=-2;
        else rc=dsh_redirect_fd(fd,target,&saved[target]);
        if (!rc) dsh_pipe_mask &= ~(1U<<target);
        if (dsh_fd_close(fd)!=0) rc=-1;
        return rc;
}

static int
dsh_open_node_fds(unsigned int flags,const kword_t *paths,int basein,int baseout,int *saved)
{
        unsigned int i;
        int rc=-1;
        saved[0]=saved[1]=saved[2]=-1;
        if (u_text_sink_flush()!=0) return -1;
        if (dsh_redirect_fd(basein,0,&saved[0]) ||
            dsh_redirect_fd(baseout,1,&saved[1])) goto fail;
        if (basein!=0) dsh_pipe_mask |= 1U;
        if (baseout!=1) dsh_pipe_mask |= 2U;
        for (i=0U;i<(flags&DSH_REDIR_COUNT);++i) {
                rc=dsh_redirect_one(paths,saved);
                if (rc) goto fail;
                paths+=dsh_record_words(paths);
        }
        return 0;
fail:
        dsh_redirect_restore(saved);
        if (rc==-2) {
                (void)u_puts(2,"DSH: CANNOT SHARE FILE POSITION");
                (void)u_crlf(2);
        }
        return -1;
}

/* Both worker modes enter the ordinary counted RUN path. The path and
 * fixed argv records are immutable in use; the syscall's pointer type
 * is not const-qualified. The caller retains the optional command
 * record until RUN has synchronously copied it. */
static int
dsh_launch_worker(struct dsh_state *st, kword_t *command,
    int infd, int outfd, int *pidp)
{
        /* /SYSTEM/EXEC/DSH, DSH, -S in native SIXBIT. */
        static const struct dsh_s6 path = { 020UL, { 0176371636445UL, 0551745704543UL, 0174463500000UL } };
        static kword_t identity[] = { 03UL, 0446350000000UL };
        static kword_t capture[] = { 02UL, 0156300000000UL };
        static kword_t wire[] = { 7UL, 0155162156626UL, 0220000000000UL };
        kword_t *argv[3];

        argv[0] = identity;
        argv[1] = wire;
        if (command != 0) {
                argv[1] = capture;
                argv[2] = command;
        }
        return dsh_launch_path(st, &path, command != 0 ? 3U : 2U,
            argv, infd, outfd, SYS_RUN_PGRP_NEW |
                (command ? 0U : SYS_RUN_SCOPED), 0U, pidp);
}

/* Read while the worker runs: waiting before draining can deadlock a full
 * pipe.  Do not retain excess output, but always consume through EOF. */
static int
dsh_capture_subst(struct dsh_state *st, const kword_t *command,
    struct dsh_s6 *result)
{
        struct u_text_reader reader;
        kword_t rec[DSH_REC_WORDS];
        kword_t pair;
        kword_t status;
        unsigned int trim;
        int readfd;
        int writefd;
        int pid;
        int n;
        int rc;
        int overflow;

        /* The parser joins only unquoted words into this record.
         * RUN needs a plain length header, without the token type. */
        if (DSH_RECORD_LEN(command) > DSH_S6_MAX_CHARS ||
            (command[0] >> DSH_RECORD_MASK_SHIFT) != 0UL)
                return DSH_ERROR;
        dsh_plain_record(command,rec);
        pair = dsh_fd_pipe();
        if (pair == (kword_t)-1)
                return DSH_ERROR;
        readfd = (int)((pair >> 18U) & 0777777UL);
        writefd = (int)(pair & 0777777UL);
        rc = dsh_launch_worker(st, rec, 0, writefd, &pid);
        (void)dsh_fd_close(writefd);
        if (rc != 0) {
                (void)dsh_fd_close(readfd);
                return rc;
        }
        dsh_s6_clear(result);
        overflow = 0;
        trim = 0U;
        (void)u_text_open_fd(&reader, readfd);
        while ((n = u_text_gets6(&reader, rec,
            DSH_REC_WORDS)) >= 0) {
                if (overflow)
                        continue;
                while (trim != 0U && !overflow) {
                        if (dsh_s6_append(result, ' ') != 0)
                                overflow = 1;
                        --trim;
                }
                if (!overflow && dsh_s6_append_record(result, rec) != 0)
                        overflow = 1;
                ++trim;
        }
        if (n != U_TEXT_EOF)
                overflow = 1;
        if (dsh_fd_close(reader.fd) != 0)
                overflow = 1;
        if (dsh_trap_collect()) {
                overflow = 1;
                (void)dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
                    SYS_EVENT_ARG(pid, SYS_EVENT_TERM));
        }
        for (;;) {
                rc = dsys_wait((unsigned int)pid, &status, 0U);
                if (rc < 0) {
                        if (!dsh_trap_collect()) break;
                        overflow = 1;
                        (void)dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
                            SYS_EVENT_ARG(pid, SYS_EVENT_TERM));
                        continue;
                }
                if (SYS_WAIT_STATUS_KIND(status) == SYS_WAIT_EXITED) break;
                (void)dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
                    SYS_EVENT_ARG(pid, SYS_EVENT_TERM));
        }
        if (rc != pid || overflow ||
            SYS_WAIT_STATUS_KIND(status) != SYS_WAIT_EXITED ||
            SYS_WAIT_STATUS_VALUE(status) != 0U)
                return DSH_ERROR;
        return 0;
}

/* Consecutive identical, ordinary operands can share an immutable
 * expanded record. The original command word is never shared:
 * alias replacement erases it. Share only non-globbing operands
 * with identical complete token (including all mask lanes).
 * Consequently glob replacement never erases a shared record;
 * the existing native rebase adjusts every reference on movement.
 * Substitution commands retain the original independent expansion
 * order. No borrowed pointers into mutable variable storage. */
static int
dsh_expand_node_argv(struct dsh_state *st, const kword_t *n,
    struct dsh_argv *v, const kword_t **paths)
{
        struct dsh_mask quote_masks[DSH_MAX_ARGS];
        struct dsh_s6 word;
        int i,argc=(int)PF62_ARGC(*n);
        int words,j,sharing=0;
        unsigned int flags=PF62_SIMPLE_FLAGS(*n);
        const kword_t *p = PF62_START(n), *previous=0;

        if (argc > (int)DSH_MAX_ARGS)
                return -1;
        for (i = 0U; i < argc; ++i) {
                words=(int)dsh_record_words(p);
                if (i>1 && !(flags&DSH_SUBST_ARG) && *p==*previous) {
                        for(j=1;j<words && p[j]==previous[j];++j)
                                ;
                        if(j==words && !sharing) {
                                /* Only inspect an equal token once before
                                 * sharing its expanded value. */
                                for (j=0; j+1<(int)DSH_RECORD_LEN(p); ++j)
                                        if (dsh_record_get(p,j)=='$' &&
                                            dsh_record_get(p,j+1)=='[')
                                                break;
                                if (j+1<(int)DSH_RECORD_LEN(p))
                                        j=-1;
                                else
                                        j=words;
                        }
                        if(j==words &&
                            (sharing || !dsh_has_wild(v->index[i-1],
                                &quote_masks[i-1]))) {
                                v->index[i]=v->index[i-1];
                                ++v->argc;
                                quote_masks[i]=quote_masks[i-1];
                                sharing=1;
                                goto next;
                        }
                }
                sharing=0;
                if ((flags & DSH_SUBST_ARG) != 0U &&
                    i == (int)DSH_SUBST_INDEX(flags)) {
                        if (dsh_capture_subst(st, p, &word) != 0)
                                return -1;
                        dsh_mask_clear(&quote_masks[i]);
                } else if (dsh_expand_record(st, p, &word, &quote_masks[i]) != 0)
                        return -1;
                if (dsh_argv_insert(v, v->argc, &word) != 0)
                        return -1;
next:
                previous=p;
                p+=words;
        }
        *paths = p;
        i = dsh_alias_expand(st, v);
        if (i < 0)
                return -1;
        return dsh_glob_argv(v, quote_masks, i);
}

static int
dsh_exec_simple_expanded(struct dsh_state *st, unsigned int flags,
    const kword_t *paths, unsigned int argc, kword_t **argv,
    int basein, int baseout, int launch_only, unsigned int pgrp_mode,
    unsigned int pgrp, int *pidp)
{
        struct dsh_s6 name;
        int saved[3];
        unsigned int oldpipes=dsh_pipe_mask;
        int own_sink=0;
        int eq;
        int builtin;
        int command = 0;
        unsigned int original_argc=argc;
        kword_t **original_argv=argv;
        int rc;
        const struct dsh_function_store *fn = 0;

        if (dsh_owned_fds & DSH_FD_BROKEN)
                return dsh_fd_status(st, DSH_ERROR);
        if (argc == 0U)
                return launch_only ? 126 : 0;
        if (dsh_s6_from_counted(&name, argv[0]) != 0)
                return DSH_ERROR;
        /* Builtins cannot be shadowed by a function. Assignments are
         * language operations, not external command lookup. */
        builtin = dsh_builtin_id(&name);
        /* COMMAND bypasses functions and does not expand a second alias.
         * Strip prefixes from the counted vector, without reevaluation. */
        while (builtin == DSH_BI_COMMAND) {
                command = 1;
                if (--argc == 0U || dsh_s6_from_counted(&name, *++argv) != 0)
                        return DSH_ERROR;
                if (dsh_s6_eq_text(&name, "-V")) {
                        builtin = DSH_BI_WHENCE;
                        break;
                }
                if (dsh_s6_eq_text(&name, "--")) {
                        if (--argc == 0U || dsh_s6_from_counted(&name, *++argv) != 0)
                                return DSH_ERROR;
                } else if (name.len != 0U && dsh_s6_get(&name, 0U) == '-')
                        return DSH_ERROR;
                builtin = dsh_builtin_id(&name);
        }
        if (builtin == DSH_BI_NONE && !command) {
                fn = dsh_find_function(&name);
                if (fn != 0 && fn->name == 0)
                        fn = 0;
                if (fn == 0 && argc == 1U && (eq = dsh_find_equal(&name)) > 0)
                        if (!launch_only) return dsh_assign_pair(st,&name,(unsigned int)eq,0);
        }
        /* Flush the current text sink before a redirection changes FD 1.
         * Inactive sinks are a no-op; failure must not replace the image. */
        if (builtin == DSH_BI_EXEC && !launch_only && u_text_sink_flush() != 0)
                return DSH_ERROR;
        if (dsh_open_node_fds(flags, paths, basein, baseout, saved) != 0) {
                dsh_pipe_mask=oldpipes;
                return dsh_fd_status(st,1);
        }
        if (launch_only) {
                if (builtin != DSH_BI_NONE || fn || (!command && argc==1U && dsh_find_equal(&name)>0))
                        rc = dsh_launch_pipeline_worker(st,original_argc,original_argv,pgrp_mode,pgrp,pidp,0,0U);
                else
                        rc = dsh_launch_external(st, argc, argv, &name, 0, 1,
                            pgrp_mode, pgrp, pidp);
        } else {
                /* Existing text ABI: builtins emit S6REC on non-TTY stdout.
                 * A containing function or capture may already own the sink. */
                if ((fn || builtin!=DSH_BI_NONE) && dsys_isatty(1)<0)
                        own_sink=u_text_sink_attach(1)==0;
                {
                        if (fn != 0)
                                rc = dsh_exec_function(st, fn, argc, argv);
                        else if (builtin == DSH_BI_EXEC)
                                rc = dsh_exec_replace(st, argc, argv, &name);
                        else if (builtin == DSH_BI_NONE)
                                rc = -1;
                        else if (builtin == DSH_BI_SOURCE || builtin == DSH_BI_DOT)
                                rc = dsh_builtin_source(st, argc, argv);
                        else if (builtin == DSH_BI_WHENCE)
                                rc = dsh_whence(st, argc, argv);
                        else if (builtin == DSH_BI_GETOPTS)
                                rc = dsh_getopts(st, argc, argv);
                        else if (builtin == DSH_BI_TRAP)
                                rc = dsh_trap_set(st, argc, argv);
                        else if (builtin == DSH_BI_LOCAL)
                                rc = dsh_local_set(st, argc, argv);
                        else if (builtin == DSH_BI_READ)
                                rc = dsh_read_builtin(st, argc, argv);
                        else
                                rc = dsh_builtin_counted(st, argc, argv, builtin);
                }
                rc = dsh_fd_status(st, rc);
                if (rc < 0)
                        rc = dsh_run_external(st, argc, argv, &name, 0, 1);
        }
        if (rc == DSH_NOT_FOUND) {
                if (builtin == DSH_BI_WHENCE)
                        (void)dsh_s6_from_counted(&name, argv[1]);
                dsh_diagnostic("DSH: NOT FOUND: ",&name);
        }
        if (own_sink && u_text_sink_detach()!=0) rc=DSH_ERROR;
        dsh_redirect_restore(saved);
        dsh_pipe_mask=oldpipes;
        rc = dsh_fd_status(st,rc);
        return rc;
}

/* Only builtins materialize operands; no builtin reads beyond slot 2.
 * SOURCE borrows its complete counted positional view. */
static int
dsh_exec_simple_node(struct dsh_state *st, const kword_t *n,
    int basein, int baseout, int launch_only, unsigned int pgrp_mode,
    unsigned int pgrp, int *pidp)
{
        struct dsh_argv v;
        const kword_t *paths;
        int rc;

        dsh_argv_init(&v);
        if (dsh_expand_node_argv(st, n, &v, &paths) != 0)
                rc = DSH_ERROR;
        else {
                if (v.data != v.local)
                        dsh_heap_trim(v.data, v.used);
                rc = dsh_exec_simple_expanded(st, PF62_SIMPLE_FLAGS(*n), paths, v.argc, v.index,
                    basein, baseout, launch_only, pgrp_mode, pgrp, pidp);
        }
        if (v.data != v.local)
                dsh_heap_free(v.data);
        return rc;
}

static unsigned int
dsh_job_status(const struct dsh_job *job)
{
        return (unsigned int)(job->meta & DSH_JOB_STATUS_MASK);
}

static unsigned int
dsh_job_state(const struct dsh_job *job)
{
        return (unsigned int)((job->meta >> DSH_JOB_STATE_SHIFT) &
            DSH_JOB_STATE_MASK);
}

static unsigned int
dsh_job_tty_mode(const struct dsh_job *job)
{
        return (unsigned int)((job->meta >> DSH_JOB_TTY_SHIFT) &
            DSH_JOB_TTY_MASK);
}

static unsigned int
dsh_job_serial(const struct dsh_job *job)
{
        return (unsigned int)((job->meta >> DSH_JOB_SERIAL_SHIFT) &
            DSH_JOB_SERIAL_MASK);
}

static void
dsh_job_meta_set(struct dsh_job *job, unsigned int status,
    unsigned int state, unsigned int tty_mode, unsigned int serial)
{
        job->meta = (kword_t)(status & DSH_JOB_STATUS_MASK) |
            ((kword_t)(state & DSH_JOB_STATE_MASK) << DSH_JOB_STATE_SHIFT) |
            ((kword_t)(tty_mode & DSH_JOB_TTY_MASK) << DSH_JOB_TTY_SHIFT) |
            ((kword_t)(serial & DSH_JOB_SERIAL_MASK) << DSH_JOB_SERIAL_SHIFT);
}

static void
dsh_job_set_state(struct dsh_job *job, unsigned int state)
{
        job->meta &= ~((kword_t)DSH_JOB_STATE_MASK << DSH_JOB_STATE_SHIFT);
        job->meta |= (kword_t)(state & DSH_JOB_STATE_MASK) <<
            DSH_JOB_STATE_SHIFT;
}

static void
dsh_job_set_status(struct dsh_job *job, unsigned int status)
{
        job->meta &= ~(kword_t)DSH_JOB_STATUS_MASK;
        job->meta |= (kword_t)(status & DSH_JOB_STATUS_MASK);
}

static void
dsh_job_set_tty(struct dsh_job *job, unsigned int tty_mode)
{
        job->meta &= ~((kword_t)DSH_JOB_TTY_MASK << DSH_JOB_TTY_SHIFT);
        job->meta |= (kword_t)(tty_mode & DSH_JOB_TTY_MASK) <<
            DSH_JOB_TTY_SHIFT;
}

static void
dsh_job_release(struct dsh_state *st, unsigned int slot)
{
        dsh_heap_free((kword_t *)st->jobs[slot]);
        st->jobs[slot] = 0;
}

static int
dsh_job_store(struct dsh_state *st, unsigned int pgrp,
    unsigned int last_pid, unsigned int remaining, unsigned int status,
    unsigned int state, unsigned int tty_mode, const struct dsh_s6 *command)
{
        int i, free_slot=-1;
        unsigned int serial;
        struct dsh_job *job;

        /* One pass: prefer an existing group over the first free slot. */
        for (i = 0; i < (int)DSH_MAX_JOBS; ++i) {
                job=st->jobs[i];
                if (job) {
                        if (job->pgrp == pgrp) break;
                } else if (free_slot < 0) free_slot=i;
        }
        if (i == (int)DSH_MAX_JOBS) {
                if (free_slot < 0) return -1;
                i=free_slot;
                job=(struct dsh_job *)dsh_heap_alloc(sizeof(struct dsh_job)/sizeof(kword_t));
                if (!job) return -1;
                st->jobs[i]=job;
                serial=++st->job_serial & DSH_JOB_SERIAL_MASK;
                if (!command) dsh_s6_clear(&job->command);
        } else serial=dsh_job_serial(job);
        if (serial == 0U)
                serial = ++st->job_serial & DSH_JOB_SERIAL_MASK;
        job->pgrp = pgrp;
        job->last_pid = last_pid;
        job->remaining = remaining;
        dsh_job_meta_set(job, status, state, tty_mode, serial);
        if (command != 0)
                (void)dsh_s6_copy(&job->command, command);
        return (int)i;
}

static int
dsh_wait_pgrp(struct dsh_state *st, unsigned int pgrp,
    unsigned int last_pid, unsigned int remaining, unsigned int last_status,
    int save_stopped)
{
        kword_t status;
        int pid;
        unsigned int kind;

        while (remaining != 0U) {
                pid = dsys_wait((dsh_pipeline_worker_active ? 0U : SYS_WAIT_PGRP_FLAG) | pgrp, &status, 0U);
                if (pid < 0) {
                        if (!dsh_trap_collect()) return DSH_ERROR;
                        if (save_stopped && dsh_job_store(st, pgrp, last_pid,
                            remaining, last_status, DSH_JOB_RUNNING,
                            DSH_JOB_TTY_NONE, 0) >= 0)
                                return DSH_WAIT_INTERRUPTED;
                        continue; /* cleanup or full table: retain ownership */
                }
                kind = SYS_WAIT_STATUS_KIND(status);
                if (kind == SYS_WAIT_EXITED) {
                        --remaining;
                        if ((unsigned int)pid == last_pid)
                                last_status = SYS_WAIT_STATUS_VALUE(status);
                        continue;
                }
                if (kind == SYS_WAIT_STOPPED) {
                        if (save_stopped &&
                            dsh_job_store(st, pgrp, last_pid, remaining,
                            last_status, DSH_JOB_STOPPED, DSH_JOB_TTY_NONE,
                            0) < 0)
                                return DSH_ERROR;
                        return 1;
                }
        }
        return (int)last_status;
}

/* Resolve an explicit slot or pgrp, or the newest eligible job.
 * Slot numbers and process group numbers are distinct namespaces. */
static int
dsh_job_find(struct dsh_state *st, unsigned int argc, const kword_t *arg,
    int stopped_only, int include_done)
{
        unsigned int number;
        int serial, best_serial, state;
        int i, best, first=0, end=DSH_MAX_JOBS;
        int explicit_group=0;

        if (argc > 2U)
                return -2;
        number = 0U;
        if (argc == 2U) {
                if (dsh_record_get(arg, 0U) == '%') {
                        if (dsh_parse_uint(arg, 1U, &number) != 0 ||
                            number == 0U || number > DSH_MAX_JOBS)
                                return -2;
                        first = (int)number - 1;
                        end = first + 1;
                } else {
                        if (dsh_parse_uint(arg, 0U, &number) != 0)
                                return -2;
                        explicit_group = 1;
                }
        }
        best = -1;
        best_serial = 0U;
        for (i = first; i < end; ++i) {
                struct dsh_job *job = st->jobs[i];

                if (!job || (explicit_group && job->pgrp != number))
                        continue;
                state = dsh_job_state(job);
                if ((!include_done && state == DSH_JOB_DONE) ||
                    (stopped_only && state != DSH_JOB_STOPPED))
                        continue;
                if (argc == 2U)
                        return i;
                serial = (int)dsh_job_serial(job);
                if (best < 0 || serial > best_serial) {
                        best = i;
                        best_serial = serial;
                }
        }
        return best;
}

static void
dsh_job_poll_one(struct dsh_state *st, unsigned int slot)
{
        struct dsh_job *job;
        kword_t status;
        int pid;
        unsigned int kind;

        job = st->jobs[slot];
        if (job == 0 || dsh_job_state(job)==DSH_JOB_DONE)
                return;
        for (;;) {
                pid = dsys_wait((dsh_pipeline_worker_active ? 0U : SYS_WAIT_PGRP_FLAG) | job->pgrp, &status,
                    SYS_WAIT_NOHANG);
                if (pid <= 0)
                        return;
                kind = SYS_WAIT_STATUS_KIND(status);
                if (kind == SYS_WAIT_EXITED) {
                        if (job->remaining != 0U)
                                --job->remaining;
                        if ((unsigned int)pid == job->last_pid)
                                dsh_job_set_status(job,
                                    SYS_WAIT_STATUS_VALUE(status));
                        if (job->remaining == 0U) {
                                dsh_job_set_state(job, DSH_JOB_DONE);
                                return;
                        }
                } else if (kind == SYS_WAIT_STOPPED)
                        dsh_job_set_state(job, DSH_JOB_STOPPED);
                else if (kind == SYS_WAIT_CONTINUED)
                        dsh_job_set_state(job, DSH_JOB_RUNNING);
        }
}

static int
dsh_builtin_jobs(struct dsh_state *st, unsigned int argc)
{
        int i;
        unsigned int state;

        if (argc != 1U)
                return 2;
        for (i = 0U; i < (int)DSH_MAX_JOBS; ++i)
                dsh_job_poll_one(st, i);
        for (i = 0U; i < (int)DSH_MAX_JOBS; ++i) {
                struct dsh_job *job=st->jobs[i];
                if (!job) continue;
                state=dsh_job_state(job);
                (void)u_putc(1, '%');
                (void)u_put_uint(1, (kword_t)(i + 1U));
                (void)u_putc(1, ' ');
                (void)u_puts(1, state == DSH_JOB_STOPPED ? "STOPPED" :
                    state == DSH_JOB_DONE ? "DONE" : "RUNNING");
                if (state == DSH_JOB_DONE) {
                        (void)u_putc(1, ' ');
                        (void)u_put_uint(1,
                            (kword_t)dsh_job_status(job));
                }
                if (job->command.len != 0U) {
                        (void)u_putc(1, ' ');
                        (void)dsh_s6_put(1, &job->command);
                }
                (void)u_crlf(1);
                if (state == DSH_JOB_DONE)
                        dsh_job_release(st, i);
        }
        return 0;
}

static int
dsh_wait_job_slot(struct dsh_state *st, unsigned int slot, int foreground)
{
        struct dsh_job *job;
        int rc;

        job = st->jobs[slot];
        if (job == 0)
                return 0;
        dsh_job_poll_one(st, slot);
        if (dsh_job_state(job) == DSH_JOB_DONE) {
                rc = (int)dsh_job_status(job);
                dsh_job_release(st, slot);
                return rc;
        }
        if (foreground && st->tty_attached) {
                unsigned int mode;

                /* TTY_SETMODE is permitted only to the current foreground
                 * process group.  Restore the stopped job's terminal-global
                 * mode while DSH still owns the TTY, then hand foreground
                 * ownership to the job before CONT. A background job that
                 * has never owned the TTY needs ordinary cooked mode. */
                mode = dsh_job_tty_mode(job);
                if (mode == DSH_JOB_TTY_NONE)
                        mode = SYS_TTY_MODE_COOKED;
                dsh_tty_give(st, job->pgrp, mode);
        }
        if (dsh_job_state(job) == DSH_JOB_STOPPED && !foreground)
                return 1;
        if (dsh_job_state(job) == DSH_JOB_STOPPED) {
                if (dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
                    SYS_EVENT_ARG(job->pgrp, SYS_EVENT_CONT)) < 0) {
                        if (foreground && st->tty_attached)
                                dsh_tty_take(st);
                        return 1;
                }
                dsh_job_set_state(job, DSH_JOB_RUNNING);
        }
        rc = dsh_wait_pgrp(st, job->pgrp, job->last_pid,
            job->remaining, dsh_job_status(job), 1);
        if (foreground && st->tty_attached) {
                unsigned int mode;

                mode = dsh_tty_mode();
                if (mode != DSH_JOB_TTY_NONE &&
                    (rc == DSH_WAIT_INTERRUPTED ||
                    dsh_job_state(job) == DSH_JOB_STOPPED))
                        dsh_job_set_tty(job, mode);
                dsh_tty_take(st);
        }
        if (rc == DSH_WAIT_INTERRUPTED) return DSH_ERROR;
        if (rc != 1 || dsh_job_state(job) != DSH_JOB_STOPPED)
                dsh_job_release(st, slot);
        return rc;
}

static int
dsh_builtin_job_control(struct dsh_state *st,unsigned int argc,
    const kword_t *arg,int builtin)
{
        struct dsh_job *job;
        unsigned int i;
        int slot,status;
        if(dsh_pipeline_worker_active && builtin!=DSH_BI_WAIT) return 126;
        if(argc>2U)
                return 2;
        if(builtin==DSH_BI_WAIT && argc==1U) {
                status=0;
                for(i=0U;i<DSH_MAX_JOBS;++i) {
                        if(st->jobs[i])
                                status=dsh_wait_job_slot(st,i,0);
                        if (dsh_trap_pending & 7U) return DSH_ERROR;
                }
                return status;
        }
        slot=dsh_job_find(st,argc,arg,builtin==DSH_BI_BG,
            builtin==DSH_BI_WAIT);
        if(slot==-2)
                return 2;
        if(slot<0)
                return 1;
        if(builtin!=DSH_BI_BG)
                return dsh_wait_job_slot(st,(unsigned int)slot,builtin==DSH_BI_FG);
        job=st->jobs[slot];
        if(dsys_procctl(SYS_PROCCTL_EVENT_PGRP,
            SYS_EVENT_ARG(job->pgrp,SYS_EVENT_CONT))<0)
                return 1;
        dsh_job_set_state(job,DSH_JOB_RUNNING);
        return 0;
}

static int
dsh_pipeline_collect(const kword_t *n,const kword_t **stages,unsigned int *countp)
{
        if (PF62_TYPE(*n) == DSH_N_PIPE) {
                if (dsh_pipeline_collect(pf62_child(n,0U),stages,countp) != 0 ||
                    dsh_pipeline_collect(pf62_child(n,1U),stages,countp) != 0)
                        return -1;
                return 0;
        }
        if (PF62_TYPE(*n) != DSH_N_SIMPLE || *countp >= DSH_PIPE_MAX_STAGES)
                return -1;
        stages[(*countp)++] = n;
        return 0;
}

static void
dsh_pipeline_label(const kword_t *const *stages,
    unsigned int count, struct dsh_s6 *label)
{
        int i;

        dsh_s6_clear(label);
        for (i = 0U; i < (int)count && (int)label->len < (int)DSH_S6_MAX_CHARS; ++i) {
                if (i != 0U) {
                        if (dsh_s6_append(label, ' ') != 0 ||
                            dsh_s6_append(label, '!') != 0 ||
                            dsh_s6_append(label, ' ') != 0)
                                return;
                }
                if (dsh_s6_append_record(label, PF62_START(stages[i])) != 0)
                        return;
        }
}

/* A scoped child retains its complete subtree until EXIT. Retry only
 * temporary kernel transitions; never address the enclosing group. */
static int
dsh_wait_inner_pipeline(const int *pids,unsigned int count,int cancel);

static int
dsh_publish_background(struct dsh_state *st, unsigned int pgrp,
    const int *pids, unsigned int count, const struct dsh_s6 *label)
{
        int slot,own_sink=0;

        slot = dsh_job_store(st, pgrp, (unsigned int)pids[count-1U], count, 0U,
            DSH_JOB_RUNNING, DSH_JOB_TTY_NONE, label);
        if (slot < 0) {
                (void)u_puts(2, "DSH: JOB TABLE FULL");
                (void)u_crlf(2);
                (void)dsh_wait_inner_pipeline(pids,count,1);
                return DSH_ERROR;
        }
        if(dsh_pipeline_worker_active && dsys_isatty(1)<0)
                own_sink=u_text_sink_attach(1)==0;
        (void)u_putc(1, '%');
        (void)u_put_uint(1, (kword_t)((unsigned int)slot + 1U));
        (void)u_crlf(1);
        if(own_sink) (void)u_text_sink_detach();
        else if(dsh_pipeline_worker_active) (void)u_text_sink_flush();
        return 0;
}

/* Native-size experiment for a self-delimiting postfix tree.
 * No interpreter or kernel changes. Only validated/trusted roots
 * may use the constant-space child accessor. */
#include "daimos-dsh-flat-arena-20261207-v63.h"
#include "dsh_lex.h"

/* Child count in low two bits, requires arguments in bit 2,
 * exactly one argument in bit 3, valid in bit 4. */
static const unsigned int shape[] = {
        16,20,18,18,18,18,17,19,21,18,18,17,0,29,29,22,17
};

static unsigned int
children(kword_t h)
{
        unsigned int type=PF62_TYPE(h);
        unsigned int n=shape[type]&3U;
        if ((type==DSH_N_IF || type==DSH_N_CASE_ARM) &&
            !(PF62_FLAGS(h)&1U))
                --n;
        return n;
}

const kword_t *
pf62_child(const kword_t *root,unsigned int slot)
{
        unsigned int n=children(*root);
        if(slot>=n)
                return 0;
        --root;
        while(--n>slot)
                root-=PF62_SPAN(*root);
        return root;
}

/* Return zero only after verifying the claimed span, node count,
 * contextual arm type, all operand extents, and exact partition.
 * Signed internal counters are bounded by the initial unsigned guard
 * and masked header fields. Each recursive call is to a strictly
 * smaller, disjoint interval.
 * A decreasing shared budget also bounds depth before recursion.
 */
static int
check(const kword_t *body,int words,int arm,
    int *budget,int *records)
{
        kword_t h;
        int type,argc,flags,n,layout,left,len,i,count;
        const kword_t *r;

        if(!words || !*budget)
                return -1;
        --*budget;
        count=*budget;
        h=body[words-1];
        type=PF62_TYPE(h);argc=PF62_ARGC(h);flags=PF62_FLAGS(h);
        if(type>=(int)(sizeof(shape)/sizeof(shape[0])) ||
            !(layout=shape[type]) || h>>34U ||
            (int)PF62_SPAN(h)!=words || argc>(int)DSH_MAX_ARGS ||
            ((type==DSH_N_CASE_ARM)!=(arm!=0U)) ||
            ((layout&4U)? !argc : argc!=0U) ||
            ((layout&8U) && argc!=1U))
                return -1;
        if(type==DSH_N_SIMPLE) {
                if((flags&4U) || ((flags&DSH_SUBST_ARG)?
                     (flags>>4)>=argc : (flags>>4U)!=0U)) return -1;
                argc+=flags&DSH_REDIR_COUNT;
        } else if((unsigned int)flags>((type==DSH_N_IF || type==DSH_N_CASE_ARM)?1U:0U))
                return -1;
        left=words-1;
        n=children(h);
        while(n) {
                --n;
                if(!left)
                        return -1;
                len=PF62_SPAN(body[left-1]);
                if(!len || len>left)
                        return -1;
                left-=len;
                if(check(body+left,len,type==DSH_N_CASE ||
                    (type==DSH_N_CASE_ARM && n==1U),budget,records))
                        return -1;
        }
        if((int)PF62_COUNT(h)!=count-*budget+1)
                return -1;
        r=body;
        for(i=0;i<argc;++i) {
                if(!left || !*records)
                        return -1;
                --*records;
                if(DSH_RECORD_LEN(r)>DSH_S6_MAX_CHARS ||
                    (i<(int)PF62_ARGC(h) ? DSH_RECORD_TYPE(r)!=DSH_T_WORD :
                        (!DSH_IS_REDIR(DSH_RECORD_TYPE(r)) ||
                         (DSH_IS_DUP(DSH_RECORD_TYPE(r)) &&
                          (DSH_RECORD_LEN(r) || (r[0]>>DSH_RECORD_MASK_SHIFT))))) ||
                    (r[0]>>DSH_RECORD_MASK_SHIFT)>017UL)
                        return -1;
                if(type==DSH_N_SIMPLE && (flags&DSH_SUBST_ARG) &&
                    i==(flags>>4) &&
                    (DSH_RECORD_QUOTED(r) ||
                     (r[0]>>DSH_RECORD_MASK_SHIFT)!=0UL))
                        return -1;
                len=dsh_record_words(r);
                if(len>left)
                        return -1;
                if (DSH_RECORD_TYPE(r)==DSH_T_HERE && !dsh_here_valid(r)) return -1;
                left-=len;
                r+=len;
        }
        return left? -1:0;
}

int
pf62_validate(const kword_t *body,unsigned int words)
{
        int budget=DSH_PARSE_MAX_NODES, records=DSH_SCRIPT_MAX_TOKENS;
        if(!body || !words || words>PF62_MAX_WORDS)
                return -1;
        return check(body,(int)words,0,&budget,&records);
}

/* Source workers previously evaluated top-level LIST elements as
 * separate source records. Preserve that active-node accounting;
 * compound children still execute as a whole. Validate the complete
 * received body before running any record. */
static int
ir60_run_records(struct dsh_state *st,const kword_t *root)
{
        int rc;
        while(PF62_TYPE(*root)==DSH_N_LIST) {
                rc=ir60_run_records(st,pf62_child(root,0U));
                if(st->exit_requested)
                        return rc;
                root=pf62_child(root,1U);
        }
        dsh_nodes_active=PF62_COUNT(*root);
        rc=dsh_exec_node(st,root);
        dsh_nodes_active=0U;
        return rc;
}

/* Short transfers are normal for a word pipe. Require EOF after
 * exactly one complete body before executing any instruction. */
static int
ir59_transfer(int fd,kword_t *p,unsigned int words,int writing)
{
        int n;
        while(words) {
                n=writing ? dsys_write_words(fd,p,words|SYS_WRITE_PIPE_NOEVENT) :
                    dsys_read_words(fd,p,words);
                if(n<=0 || (unsigned int)n>words)
                        return -1;
                p+=n;
                words-=(unsigned int)n;
        }
        return 0;
}

int
dsh_ir_worker_v62(struct dsh_state *st)
{
        kword_t header,extra,*body;
        unsigned int words;
        int rc=DSH_ERROR;
        if(ir59_transfer(0,&header,1U,0) ||
            (header>>18U)!=0137UL || !(header&0777777UL) ||
            (header&0777777UL)>PF62_MAX_WORDS)
                return DSH_ERROR;
        words=(unsigned int)(header&0777777UL);
        body=dsh_heap_alloc(words);
        if(!body) {
                /* Consume the promised body on allocation refusal. */
                while(words-- && !ir59_transfer(0,&extra,1U,0)) ;
                return DSH_ERROR;
        }
        if(!ir59_transfer(0,body,words,0) &&
            dsys_read_words(0,&extra,1U)==0 &&
            !pf62_validate(body,words))
                rc=ir60_run_records(st,body+words-1U);
        dsh_heap_free(body);
        return rc;
}

static int
dsh_exec_background_group(struct dsh_state *st,const kword_t *group)
{
        struct dsh_s6 label;
        kword_t pair, header;
        const kword_t *root;
        int read_fd,write_fd,pid,rc;

        dsh_s6_clear(&label);
        label.len=5U;
        label.words[0]=0424547515600UL; /* SIXBIT BEGIN */
        root=pf62_child(group,0U);
        header=(0137UL<<18U)|PF62_SPAN(*root);
        pair=dsh_fd_pipe();
        if(pair==(kword_t)-1)
                return DSH_ERROR;
        read_fd=(int)((pair>>18U)&0777777UL);
        write_fd=(int)(pair&0777777UL);
        rc=dsh_launch_worker(st,0,read_fd,1,&pid);
        (void)dsh_fd_close(read_fd);
        if(rc!=0) {
                (void)dsh_fd_close(write_fd);
                return rc;
        }
        rc=ir59_transfer(write_fd,&header,1U,1);
        if(!rc)
                rc=ir59_transfer(write_fd,(kword_t *)PF62_START(root),
                    (unsigned int)(header&0777777UL),1);
        (void)dsh_fd_close(write_fd);
        if(rc!=0) {
                (void)dsh_wait_inner_pipeline(&pid,1U,1);
                return DSH_ERROR;
        }
        return dsh_publish_background(st,(unsigned int)pid,&pid,1U,&label);
}

/* Nested foreground pipelines belong to the enclosing job's group.
 * Only wait for direct stage children. On partial launch failure close
 * endpoints first, then terminate the started stages, not the group. */
static int
dsh_wait_inner_pipeline(const int *pids,unsigned int count,int cancel)
{
        unsigned int i,refused=0U,pass;
        kword_t status;
        int rc,result=0;
        if (cancel)
                for (i=0U;i<count;++i) {
                        do {
                                rc=dsys_procctl(SYS_PROCCTL_SCOPE_CANCEL,
                                    (unsigned int)pids[i]);
                                if(rc==SYS_SCOPE_CANCEL_BUSY) (void)dsys_sleep(1U);
                        } while(rc==SYS_SCOPE_CANCEL_BUSY);
                        if(rc) {refused|=1U<<i;result=DSH_ERROR;}
                }
        /* Reap accepted cancellations first, even if a different child
         * was refused. Still own every refused PID until its exact WAIT;
         * never substitute group TERM or discard a valid live child. */
        for(pass=0U;pass<=(refused!=0U);++pass)
                for (i=0U;i<count;++i) {
                        if(((refused>>i)&1U)!=pass) continue;
                        do {
                                rc=dsys_wait((unsigned int)pids[i],&status,0U);
                                if (rc<0 && dsh_trap_collect()) continue;
                                if (rc!=pids[i]) {result=DSH_ERROR;break;}
                                if (SYS_WAIT_STATUS_KIND(status)==SYS_WAIT_EXITED) {
                                        if (i+1U==count && result==0)
                                                result=(int)SYS_WAIT_STATUS_VALUE(status);
                                        break;
                                }
                        } while (1);
                }
        return result;
}

static int dsh_launch_background_tree(struct dsh_state *,const kword_t *);

static int
dsh_exec_pipeline(struct dsh_state *st,const kword_t *root,int background)
{
        struct dsh_s6 label;
        const kword_t *stages[DSH_PIPE_MAX_STAGES];
        unsigned int count;
        int i;
        unsigned int pgrp;
        int prev_read;
        int next_read;
        int next_write;
        int pid;
        int last_pid;
        int inner_pids[DSH_PIPE_MAX_STAGES];
        unsigned int started=0U;
        int rc;
        kword_t pair;

        if (background && dsh_pipeline_worker_active) return 126;
        count = 0U;
        if (dsh_pipeline_collect(root,stages,&count) != 0 ||
            count == 0U)
                return 126;
        dsh_pipeline_label(stages,count,&label);
        pgrp = 0U;
        last_pid = -1;
        prev_read = -1;
        for (i = 0; i < (int)count; ++i) {
                int infd;
                int outfd;
                unsigned int mode = SYS_RUN_SCOPED | (dsh_pipeline_worker_active ?
                    SYS_RUN_PGRP_INHERIT : (i == 0U ?
                    SYS_RUN_PGRP_NEW : SYS_RUN_PGRP_JOIN));

                next_read = -1;
                next_write = -1;
                if (i + 1 < (int)count) {
                        pair = dsh_fd_pipe();
                        if (pair == (kword_t)-1) {
                                rc = DSH_ERROR;
                                goto pipeline_launch_fail;
                        }
                        next_read = (int)((pair >> 18U) & 0777777UL);
                        next_write = (int)(pair & 0777777UL);
                }
                infd = prev_read >= 0 ? prev_read : 0;
                outfd = next_write >= 0 ? next_write : 1;
                pid = -1;
                rc = dsh_exec_simple_node(st, stages[i], infd,
                    outfd, 1, mode, pgrp, &pid);
                /* A post-RUN descriptor restoration failure still owns
                 * the child; record it before testing the launch status. */
                if (pid >= 0) {
                        inner_pids[started++]=pid;
                        last_pid=pid;
                        if (i==0U && !dsh_pipeline_worker_active)
                                pgrp=(unsigned int)pid;
                }
                if (rc != 0)
                        goto pipeline_launch_fail;
                if (pid < 0) {
                        rc = DSH_ERROR;
                        goto pipeline_launch_fail;
                }
                if (prev_read >= 0)
                        (void)dsh_fd_close(prev_read);
                if (next_write >= 0)
                        (void)dsh_fd_close(next_write);
                prev_read = next_read;
                if (i == 0U && !dsh_pipeline_worker_active) {
                        pgrp = (unsigned int)pid;
                        /* Noninteractive group workers cannot steal the
                         * original shell's foreground TTY ownership. */
                        if (!background && st->interactive &&
                            st->tty_attached)
                                dsh_tty_give(st, pgrp, SYS_TTY_MODE_COOKED);
                }
                last_pid = pid;
        }
        if (dsh_pipeline_worker_active)
                return dsh_wait_inner_pipeline(inner_pids,started,0);
        if (background)
                return dsh_publish_background(st, pgrp,inner_pids,count,&label);
        rc = dsh_wait_pgrp(st, pgrp, (unsigned int)last_pid, count, 0U, 1);
        if (rc == 1 || rc == DSH_WAIT_INTERRUPTED) {
                for (i = 0; i < (int)DSH_MAX_JOBS; ++i) {
                        struct dsh_job *job = st->jobs[i];
                        if (job && job->pgrp == pgrp) {
                                (void)dsh_s6_copy(&job->command,
                                    &label);
                                if (st->interactive && st->tty_attached) {
                                        unsigned int mode;

                                        mode = dsh_tty_mode();
                                        if (mode != DSH_JOB_TTY_NONE)
                                                dsh_job_set_tty(job, mode);
                                }
                                break;
                        }
                }
        }
        if (st->interactive)
                dsh_tty_take(st);
        return rc == DSH_WAIT_INTERRUPTED ? DSH_ERROR : rc;

pipeline_launch_fail:
        if (prev_read >= 0)
                (void)dsh_fd_close(prev_read);
        if (next_read >= 0)
                (void)dsh_fd_close(next_read);
        if (next_write >= 0)
                (void)dsh_fd_close(next_write);
        (void)dsh_wait_inner_pipeline(inner_pids,started,1);
        if (!background && st->interactive && st->tty_attached)
                dsh_tty_take(st);
        return rc;
}

static int
dsh_exec_loop(struct dsh_state *st,const kword_t *n,int until)
{
        int cond, flow;
        int status = 0;

        ++dsh_loop_depth;
        for (;;) {
                cond = dsh_exec_node(st,pf62_child(n,0U));
                flow = dsh_loop_flow(st);
                if (flow != 0) {
                        status = cond;
                        if (flow < 0)
                                break;
                        continue;
                }
                if ((!until && cond != 0) || (until && cond == 0))
                        break;
                status = dsh_exec_node(st,pf62_child(n,1U));
                if (dsh_loop_flow(st) < 0)
                        break;
        }
        --dsh_loop_depth;
        return status;
}

static int
dsh_exec_for(struct dsh_state *st,const kword_t *n)
{
        struct dsh_s6 value, name;
        unsigned int i;
        const kword_t *p;
        int status;

        (void)dsh_s6_from_counted(&name, ir58_arg(n,0));
        p = ir58_arg(n,1U);
        status = 0;
        ++dsh_loop_depth;
        for (i = 1U; i < PF62_ARGC(*n); ++i) {
                if (dsh_expand_record(st, p, &value, 0) != 0 ||
                    dsh_assign_var(st, &name, &value, 0) != 0) {
                        status = DSH_ERROR;
                        break;
                }
                p += dsh_record_words(p);
                status = dsh_exec_node(st,pf62_child(n,0U));
                if (dsh_loop_flow(st) < 0)
                        break;
        }
        --dsh_loop_depth;
        return status;
}

/* Return selected body through out, null for no match; -1 on
 * expansion failure. Scratch dies before the selected body executes. */
static int
dsh_case_select(struct dsh_state *st,const kword_t *n,const kword_t **out)
{
        struct dsh_s6 value, pattern;
        struct dsh_mask pattern_quote;
        const kword_t *arm;
        int i;

        if (PF62_ARGC(*n) != 1U ||
            dsh_expand_record(st, ir58_arg(n,0), &value, 0) != 0)
                return -1;
        arm = pf62_child(n,0U);
        while (arm) {
                const kword_t *p;
                if (PF62_TYPE(*arm) != DSH_N_CASE_ARM)
                        return -1;
                p = PF62_START(arm);
                for (i = 0; i < (int)PF62_ARGC(*arm); ++i) {
                        if (dsh_expand_record(st, p, &pattern, &pattern_quote) != 0)
                                return -1;
                        if (dsh_wild_match(&value,&pattern,&pattern_quote,0,(int)pattern.len)) {
                                *out=pf62_child(arm,0U);
                                return 0;
                        }
                        p += dsh_record_words(p);
                }
                arm = pf62_child(arm,1U);
        }
        *out=0;
        return 0;
}

/* Tail transitions reuse this evaluator frame. Only evaluations whose
 * result must be inspected (conditions and non-final list elements)
 * recurse through the status-publishing boundary. */
static int
dsh_exec_node(struct dsh_state *st, const kword_t *n)
{
        int status, type;

        for (;;) {
                if (!n) {
                        status = DSH_ERROR;
                        break;
                }
                type = PF62_TYPE(*n);
                switch (type) {
                case DSH_N_EMPTY:
                        status = 0;
                        goto done;
                case DSH_N_SIMPLE:
                        status = dsh_exec_simple_node(st, n, 0, 1, 0,
                            SYS_RUN_PGRP_INHERIT, 0U, 0);
                        goto done;
                case DSH_N_LIST:
                case DSH_N_AND:
                case DSH_N_OR:
                case DSH_N_IF:
                        status = dsh_exec_node(st, pf62_child(n, 0U));
                        if (dsh_flow_pending(st))
                                goto done;
                        if ((type == DSH_N_AND && status != 0) ||
                            (type == DSH_N_OR && status == 0))
                                goto done;
                        if (type == DSH_N_IF && status != 0) {
                                n = pf62_child(n, 2U);
                                if (!n) {
                                        status = 0;
                                        goto done;
                                }
                        } else
                                n = pf62_child(n, 1U);
                        break;
                case DSH_N_NOT:
                        status = dsh_exec_node(st, pf62_child(n, 0U));
                        if (!dsh_flow_pending(st))
                                status = status == 0 ? 1 : 0;
                        goto done;
                case DSH_N_FOR:
                        status = dsh_exec_for(st, n);
                        goto done;
                case DSH_N_WHILE:
                case DSH_N_UNTIL:
                        status = dsh_exec_loop(st, n, type == DSH_N_UNTIL);
                        goto done;
                case DSH_N_CASE:
                        if (dsh_case_select(st, n, &n)) {
                                status = DSH_ERROR;
                                goto done;
                        }
                        if (!n) {
                                status = 0;
                                goto done;
                        }
                        break;
                case DSH_N_GROUP:
                        n = pf62_child(n, 0U);
                        break;
                case DSH_N_PIPE:
                        status = dsh_exec_pipeline(st, n, 0);
                        goto done;
                case DSH_N_BG:
                        n = pf62_child(n, 0U);
                        if (dsh_pipeline_worker_active) {
                                status=dsh_launch_background_tree(st,n);goto done;
                        }
                        if (PF62_TYPE(*n) == DSH_N_PIPE || PF62_TYPE(*n) == DSH_N_SIMPLE)
                                status = dsh_exec_pipeline(st, n, 1);
                        else if (PF62_TYPE(*n) == DSH_N_GROUP)
                                status = dsh_exec_background_group(st, n);
                        else
                                status = 126;
                        goto done;
                case DSH_N_DEF:
                        status = dsh_define_function(st, n);
                        goto done;
                case DSH_N_SUBST:
                        status = 126;
                        goto done;
                default:
                        status = DSH_ERROR;
                        goto done;
                }
        }
done:
        /* Publish every completed command, including recursive children. */
        status = dsh_fd_status(st, status);
        st->status = (unsigned int)status;
        (void)dsh_trap_poll(st);
        return status;
}

static int
dsh_script_depth(struct dsh_script *script, const kword_t *tokens,
    unsigned int ntokens)
{
        int i;
        int depth;

        depth = (int)script->depth;
        for (i = 0U; i < (int)ntokens; ++i) {
                unsigned int kw = dsh_record_kw(tokens);
                tokens+=dsh_record_words(tokens);
                if (kw >= DSH_K_IF && kw <= DSH_K_BEGIN)
                        ++depth;
                else if (kw >= DSH_K_FI && kw <= DSH_K_END) {
                        --depth;
                        if (depth < 0)
                                return DSH_E_SYNTAX;
                }
        }
        script->depth = (unsigned int)depth;
        return DSH_OK;
}

void
dsh_script_init(struct dsh_script *script)
{
        if (script == 0)
                return;
        dsh_heap_free((kword_t *)script->tokens);
        script->tokens = 0;
        script->words = 0U;
        script->ntokens = 0U;
        script->depth = 0U;
}

/* Flat lexer records need no per-token pointer table. Appending a
 * line does not move earlier payload on a successful in-place grow.
 * A failed fill leaves the original prefix intact. */
static int
dsh_script_append(struct dsh_script *script,const struct dsh_line *line)
{
        kword_t *payload,*old;
        unsigned int count,actual,words,actual_words;
        int base;
        int i,total,at;
        int rc;

        base=script->ntokens;
        if(base) {
                if(base>=(int)DSH_SCRIPT_MAX_TOKENS)
                        return DSH_E_OVERFLOW;
                ++base;
        }
        rc=dsh_parser_entries_v110.lex(line,DSH_SCRIPT_MAX_TOKENS-base,&count,0,0,&words);
        if(rc!=DSH_OK || !count)
                return rc;
        at=script->words;
        total=at+words+(base!=0U);
        old=(kword_t *)script->tokens;
        payload=old;
        if(!dsh_heap_grow(payload,total)) {
                payload=dsh_heap_alloc(total);
                if(!payload)
                        return DSH_E_OVERFLOW;
                for(i=0;i<at;++i)
                        payload[i]=old[i];
        }
        if(base)
                payload[at++]=(kword_t)DSH_T_SEMI<<DSH_RECORD_TYPE_SHIFT;
        rc=dsh_parser_entries_v110.lex(line,count,&actual,0,payload+at,&actual_words);
        if(rc!=DSH_OK || actual!=count || actual_words!=words) {
                if(payload!=old)
                        dsh_heap_free(payload);
                else
                        dsh_heap_trim(payload,script->words);
                return rc!=DSH_OK?rc:DSH_E_ARG;
        }
        if(payload!=old)
                dsh_heap_free(old);
        script->tokens=(dsh_record *)payload;
        script->ntokens=base+count;
        script->words=total;
        return DSH_OK;
}

/* Once a complete source record is collected, its raw line is dead.
 * Reuse the 48-word input/RUN union for the two delayed redirects.
 * Grow the token allocation by the maximum new header count and
 * shift the input right. Output consumes the prefix in source order.
 * If fragmentation prevents growth, allocate a separate output
 * extent; both paths use exactly the same flat parser. */
typedef char pf63_scratch_fits[
    DSH_RUN_LOCAL_WORDS>=PF63_SCRATCH_WORDS ? 1 : -1];

static int
dsh_script_execute(struct dsh_state *st, struct dsh_script *script,
    int *status)
{
        struct dsh_script *saved_workspace;
        kword_t *body,*input;
        unsigned int root,used,words;
        int base,capacity,reserve,i;
        int rc;

        if (script->ntokens == 0U) {
                dsh_script_init(script);
                *status = 0;
                return DSH_OK;
        }
        base = dsh_nodes_active;
        if (base >= (int)DSH_PARSE_MAX_NODES)
                return DSH_E_OVERFLOW;
        capacity = (int)script->ntokens*2;
        if (capacity > (int)DSH_PARSE_MAX_NODES-base)
                capacity = (int)DSH_PARSE_MAX_NODES-base;
        reserve = script->words+capacity;
        input=(kword_t *)script->tokens;
        body=input;
        if(dsh_heap_grow(body,reserve)) {
                i=script->words;
                while(i) {
                        --i;
                        body[i+capacity]=body[i];
                }
                input=body+capacity;
                script->tokens=0; /* Transfer allocation ownership. */
        } else {
                body=dsh_heap_alloc(reserve);
                if(!body)
                        return DSH_E_OVERFLOW;
        }
        rc=dsh_parser_entries_v110.parse(input,script->ntokens,body,reserve,
            capacity,&root,&used,0,&words,0,dsh_run_block);
        dsh_script_init(script);
        if (rc == DSH_OK) {
                /* Keep the reserved extent across sequential source lines.
                 * Retained function definitions own copies; active bodies
                 * remain private while nested SOURCE borrows the workspace.
                 * The next append overwrites the dead body from word zero. */
                dsh_nodes_active = base+used;
                saved_workspace = dsh_script_workspace;
                dsh_script_workspace = script;
                *status = dsh_exec_node(st,body+root);
                dsh_script_workspace = saved_workspace;
                dsh_nodes_active = base;
                script->tokens = (dsh_record *)body;
        } else
                dsh_heap_free(body);
        return rc;
}

/* Pending here-document owns only the tail of the existing token arena.
 * One document per physical command line, last two tokens << DELIMITER.
 * On completion replace delimiter by a typed opaque S6REC record. No
 * additional persistent state or temporary files; the body fits one pipe. */
#define DSH_HERE_PENDING 0400000U
#define DSH_HERE_FAILED  0200000U

static int
dsh_here_start(struct dsh_script *script, unsigned int base)
{
        unsigned int i;
        kword_t *p;
        p=(kword_t *)script->tokens;
        for (i=0U;i<base;++i) p+=dsh_record_words(p);
        for (i=base;i<script->ntokens;++i,p+=dsh_record_words(p)) {
                if (DSH_RECORD_TYPE(p)!=DSH_T_HERE) continue;
                if (i+2U!=script->ntokens) return DSH_E_SYNTAX;
                p=p+dsh_record_words(p);
                if (DSH_RECORD_TYPE(p)!=DSH_T_WORD || !DSH_RECORD_LEN(p))
                        return DSH_E_SYNTAX;
                /* Prevent delimiter keywords from changing block depth. */
                p[0]=(p[0]&~((kword_t)037U<<DSH_RECORD_TYPE_SHIFT)) |
                    ((kword_t)DSH_T_HERE<<DSH_RECORD_TYPE_SHIFT);
                return 1;
        }
        return 0;
}

static int
dsh_here_feed(struct dsh_script *script,const struct dsh_line *line)
{
        kword_t *p,*old,*data,*base;
        unsigned int i,off,used,n,total,indexwords;
        old=(kword_t *)script->tokens;
        indexwords=0U;
        p=old;
        for (i=1U;i<script->ntokens;++i) p+=dsh_record_words(p);
        off=(unsigned int)(p-old);
        data=p+dsh_record_words(p);
        used=script->words+indexwords-(unsigned int)(data-old);
        for (i=0U;i<line->len && i<DSH_RECORD_LEN(p);++i)
                if (dsh_line_get(line,i)!=dsh_record_get(p,i)) break;
        if (i==line->len && i==DSH_RECORD_LEN(p)) {
                if (script->depth&DSH_HERE_FAILED) return DSH_E_OVERFLOW;
                p[0]=((kword_t)(DSH_T_HERE|DSH_T_QUOTED)<<DSH_RECORD_TYPE_SHIFT)|used*6U;
                for (i=0U;i<used;++i) p[i+1U]=data[i];
                script->words=off-indexwords+1U+used;
                script->depth &= ~DSH_HERE_PENDING;
                dsh_heap_trim(old,script->words+indexwords);
                return 0;
        }
        if (script->depth&DSH_HERE_FAILED) return 1;
        n=1U+(line->len+5U)/6U;
        if (n>DSH_HERE_WORDS-used) goto overflow;
        total=indexwords+script->words+n;
        base=old;
        if (!dsh_heap_grow(old,total)) {
                base=dsh_heap_alloc(total);
                if (!base) goto overflow;
                for (i=0U;i<indexwords+script->words;++i) base[i]=old[i];
                dsh_heap_free(old);
                script->tokens=(dsh_record *)base;
        }
        data=base+indexwords+script->words;
        data[0]=(1UL<<30U)|line->len;
        for (i=1U;i<n;++i) data[i]=line->words[i-1U];
        script->words+=n;
        return 1;
overflow:
        /* Drain through the delimiter, never execute a rejected body. */
        script->depth |= DSH_HERE_FAILED;
        return 1;
}

int
dsh_script_feed(struct dsh_state *st, struct dsh_script *script,
    const struct dsh_line *line, int *status, unsigned int *need_more)
{
        unsigned int old,base,old_words;
        int rc;

        if (st == 0 || script == 0 || line == 0 || status == 0 ||
            need_more == 0)
                return DSH_E_ARG;
        *need_more = 0U;
        *status = (int)st->status;
        if (script->depth & DSH_HERE_PENDING) {
                rc=dsh_here_feed(script,line);
                if (rc<0) return rc;
                if (rc || script->depth) {
                        *need_more=1U;
                        return DSH_OK;
                }
                return dsh_script_execute(st,script,status);
        }
        old = script->ntokens;
        old_words=script->words;
        rc = dsh_script_append(script, line);
        if (rc != DSH_OK)
                return rc;
        if (old == script->ntokens) {
                *need_more = script->depth != 0U;
                return DSH_OK;
        }
        base = old + (old != 0U);
        {
                int here=dsh_here_start(script,base);
                if (here<0) return here;
                rc = dsh_script_depth(script,(kword_t *)script->tokens+old_words+(old!=0U),
            script->ntokens - base);
                if (rc != DSH_OK) return rc;
                if (here) script->depth |= DSH_HERE_PENDING;
        }
        if (script->depth != 0U) {
                *need_more = 1U;
                return DSH_OK;
        }
        rc = dsh_script_execute(st, script, status);
        return rc;
}

int
dsh_script_finish(struct dsh_state *st, struct dsh_script *script,
    int *status)
{
        if (st == 0 || script == 0 || status == 0)
                return DSH_E_ARG;
        if (script->depth != 0U)
                return DSH_E_SYNTAX;
        return dsh_script_execute(st, script, status);
}

/* -C and -S share the interactive script's one token arena and the
 * same AST allocator. No second 32-token array on the user stack. */
int
dsh_execute_line(struct dsh_state *st, const struct dsh_line *line,
    struct dsh_script *script)
{
        int status;
        int rc;

        dsh_script_init(script);
        rc = dsh_script_append(script, line);
        if (rc == DSH_OK)
                rc = dsh_script_execute(st, script, &status);
        dsh_script_init(script);
        if (rc == DSH_OK)
                return status;
        (void)u_puts(2, "DSH: SYNTAX");
        (void)u_crlf(2);
        return DSH_ERROR;
}

#define DSH_PIPE_COMPACT 1
#include "dsh_pipe_worker_v155.h"
#include "dsh_pipe_functions_v140.h"

/* Each local background job is one scoped supervisor in the inherited
 * process group. Its full snapshot is atomic, not a private control pipe. */
static int
dsh_launch_background_tree(struct dsh_state *st,const kword_t *root)
{
        struct dsh_s6 label;
        int pid,rc;
        rc=dsh_launch_pipeline_worker(st,0U,0,SYS_RUN_SCOPED|SYS_RUN_PGRP_INHERIT,
            0U,&pid,PF62_START(root),PF62_SPAN(*root));
        if(rc) return rc;
        dsh_s6_clear(&label);label.len=2U;label.words[0]=0424700000000UL;
        return dsh_publish_background(st,(unsigned int)pid,&pid,1U,&label);
}
