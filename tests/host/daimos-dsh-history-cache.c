/* Exercise the actual DSH history code and S6REC reader. File and
 * optional allocator are controlled independently of the PDP-6 kernel.
 */
#define DSH_ENABLE_HISTORY 1
#define main dsh_application_main
#include "dsh.c"
#include "dsh_interactive.c"
#undef main

#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

struct allocation {
        unsigned int words;
        kword_t data[];
};
static unsigned int used, budget, reads, warnings, fail_write;
static unsigned int write_calls, read_calls, fail_open, fail_seek, fail_read;
static unsigned int seek_calls, fail_seek_at;
static int unknown_write, short_write;
static const char *last_warning;
static kword_t file_words[2048];
static unsigned int file_size, file_pos;
static int active, refuse_close;

kword_t *
dsh_heap_try(unsigned int words)
{
        struct allocation *p;

        if (words > budget - used)
                return 0;
        p = malloc(sizeof(*p) + words * sizeof(kword_t));
        if (p == 0)
                abort();
        p->words = words;
        used += words;
        return p->data;
}

kword_t *
dsh_heap_alloc(unsigned int words)
{
        return dsh_heap_try(words);
}

void
dsh_heap_free(kword_t *words)
{
        struct allocation *p;

        if (words == 0)
                return;
        p = (struct allocation *)((char *)words -
            offsetof(struct allocation, data));
        used -= p->words;
        free(p);
}

int
dsys_open(kword_t *path, unsigned int flags)
{
        unsigned int i;

        /* OPEN consumes the complete, zero-padded counted path. */
        if (path[0]!=1UL || path[1]!=((kword_t)('H'-040)<<30U)) abort();
        for (i=2U;i<U_PATH_WORDS;++i) if(path[i]) abort();
        if (active || fail_open) return -1;
        active = 1;
        if (flags == SYS_O_RDONLY) {
                ++reads;
                file_pos = 0U;
        } else if (flags == (SYS_O_RDWR | SYS_O_CREAT | SYS_O_APPEND))
                file_pos = file_size;
        else
                abort();
        return 3;
}

/* These fixtures allocate only nonstandard FILE slots. */
int dsys_dup2(int fd, int dst) { (void)fd; (void)dst; abort(); }

int
dsys_close(int fd)
{
        if (fd != 3 || !active || refuse_close) return -1;
        active = 0;
        return 0;
}

int
dsys_read_words(int fd, kword_t *words, unsigned int n)
{
        unsigned int i;

        ++read_calls;
        if (fd != 3 || fail_read)
                return -1;
        if (n > file_size - file_pos)
                n = file_size - file_pos;
        for (i = 0U; i < n; ++i)
                words[i] = file_words[file_pos++];
        return (int)n;
}

kword_t
dsys_seek(int fd, kword_t offset, unsigned int whence)
{
        ++seek_calls;
        if (fd != 3 || fail_seek || (fail_seek_at && seek_calls==fail_seek_at) ||
            whence != SYS_SEEK_SET || offset > file_size)
                return (kword_t)-1L;
        file_pos = (unsigned int)offset;
        return offset;
}

int
dsys_write_words(int fd, kword_t *words, unsigned int n)
{
        unsigned int i;
        ++write_calls;
        if ((n & ~0777777U) != SYS_WRITE_RECORD_APPEND) abort();
        n &= 0777777U;
        if (!n || n > SYS_WRITE_RECORD_MAX || !active) abort();
        if (fd != 3 || fail_write || n > 2048U - file_size)
                return -1;
        if (unknown_write < 0) return SYS_WRITE_RECORD_UNKNOWN;
        if (short_write) return (int)n-1;
        for (i = 0U; i < n; ++i)
                file_words[file_size++] = words[i];
        return unknown_write ? SYS_WRITE_RECORD_UNKNOWN : (int)n;
}

int
u_puts(int fd, const char *s)
{
        if (fd == 2) {
                ++warnings;
                last_warning=s;
        }
        return 0;
}

int
u_crlf(int fd)
{
        (void)fd;
        return 0;
}

static void
record(unsigned int len, unsigned int code)
{
        unsigned int i;

        dsh_line_clear(&dsh_input_line);
        dsh_input_line.len = len;
        for (i = 0U; i < len; ++i)
                dsh_input_line.words[i / 6U] |=
                    (kword_t)code << (30U - 6U * (i % 6U));
        dsh_history_add();
}

static int
recall(unsigned int index, unsigned int len, unsigned int code)
{
        struct dsh_line line;
        unsigned int i;

        if (!dsh_history_get(index, &line) || line.len != len)
                return 0;
        for (i = 0U; i < len; ++i)
                if (dsh_line_get(&line, i) != (int)(code + 040U))
                        return 0;
        return 1;
}

#ifndef HISTORY_TEST_ENTRY
#define HISTORY_TEST_ENTRY main
#endif
int
HISTORY_TEST_ENTRY(void)
{
        unsigned int i, old_size, old_reads;
        struct dsh_line line;

        /* No persistence: oldest entries are discarded as the cache fills. */
        budget = 20U;
        record(30U, 1U);
        record(30U, 2U);
        record(30U, 3U);
        if (used != 14U || dsh_history_count != 2U ||
            !recall(0U, 30U, 3U) || !recall(1U, 30U, 2U) ||
            dsh_history_get(2U, &line))
                return 1;
        dsh_history_discard();
        if (used != 0U || dsh_history != 0 || dsh_history_count != 0U ||
            dsh_history_cost != 0U)
                return 2;
        budget = 0U;
        record(30U, 4U);
        if (used != 0U || dsh_history_get(0U, &line))
                return 3;

        /* Retain the former 512-word ceiling, including worst-case
         * heap overhead, even when the optional allocator has ample room. */
        budget = 1000U;
        for (i = 0U; i < 16U; ++i)
                record(180U, i + 1U);
        if (dsh_history_count != 14U || dsh_history_cost != 504U ||
            used != 448U || !recall(13U, 180U, 3U) ||
            dsh_history_get(14U, &line))
                return 11;
        dsh_history_discard();

        /* Persistent file is unchanged by cache eviction. */
        budget = 1000U;
        dsh_history_persistent = DSH_HISTORY_CHECK;
        if (dsh_s6_append(&dsh_history_path, 'H') != 0)
                return 4;
        for (i = 0U; i < 20U; ++i)
                record(i + 1U, i + 1U);
        old_reads = reads;
        if (dsh_history_count != 16U || !recall(0U, 20U, 20U) ||
            !recall(15U, 5U, 5U) || reads != old_reads ||
            dsh_history_get(16U, &line))
                return 5;
        old_size = file_size;
        dsh_history_discard();
        if (used != 0U || file_size != old_size ||
            !recall(0U, 20U, 20U) || !recall(15U, 5U, 5U) ||
            used != 0U || reads != old_reads + 2U)
                return 6;

        /* Both the initial seek and a seek after scanning must suppress
         * recall, close the same owned descriptor and leave the file intact. */
        fail_seek_at=seek_calls+1U;
        if(dsh_history_get(0U,&line) || active || file_size!=old_size) return 16;
        fail_seek_at=seek_calls+2U;
        if(dsh_history_get(0U,&line) || active || file_size!=old_size) return 17;
        fail_seek_at=0U;
        if(!recall(0U,20U,20U) || active) return 18;

        budget = 0U;
        record(180U, 21U);
        if (used != 0U || !recall(0U, 180U, 21U) ||
            !recall(1U, 20U, 20U))
                return 7;

        /* A failed append leaves RAM recall intact. After discard, the
         * last durable record remains available without cache allocation.
         */
        budget = 100U;
        fail_write = 1U;
        old_size = file_size;
        record(12U, 22U);
        if (!recall(0U, 12U, 22U) || dsh_history_get(1U, &line) ||
            file_size != old_size || warnings != 1U)
                return 8;
        dsh_history_discard();
        if (!recall(0U, 180U, 21U))
                return 9;
        fail_write = 0U;
        file_words[file_size++] = DSH_HISTORY_S6REC_TEXT | 180UL;
        if (!recall(0U, 180U, 21U) || warnings != 2U)
                return 10;
        /* A provider refusal keeps the reader open and suppresses recall.
         * The shared owner can still release the original FILE later. */
        refuse_close = 1;
        if (dsh_history_get(0U, &line) || !active) return 12;
        refuse_close = 0;
        if (dsh_fd_close(3) != 0 || active) return 13;
        dsh_history_discard();
        file_size = 0U; budget = 100U;
        dsh_history_persistent = DSH_HISTORY_CHECK;
        refuse_close = 1;
        record(12U, 23U);
        if (!dsh_history_disk_dirty || !active || !recall(0U,12U,23U)) return 14;
        refuse_close = 0;
        if (dsh_fd_close(3) != 0 || active) return 15;
        dsh_history_discard();
        puts("DSH packed history, eviction, disk recall and close/write refusal: PASS");
        return 0;
}
