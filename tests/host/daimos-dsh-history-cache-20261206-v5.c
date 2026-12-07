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
static kword_t file_words[2048];
static unsigned int file_size, file_pos;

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
        (void)path;
        if (flags == SYS_O_RDONLY) {
                ++reads;
                file_pos = 0U;
        } else if (flags == (SYS_O_WRONLY | SYS_O_CREAT | SYS_O_APPEND))
                file_pos = file_size;
        else
                abort();
        return 3;
}

int
dsys_close(int fd)
{
        return fd == 3 ? 0 : -1;
}

int
dsys_read_words(int fd, kword_t *words, unsigned int n)
{
        unsigned int i;

        if (fd != 3)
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
        if (fd != 3 || whence != SYS_SEEK_SET || offset > file_size)
                return (kword_t)-1L;
        file_pos = (unsigned int)offset;
        return offset;
}

int
u_write_words_all(int fd, const kword_t *words, unsigned int n)
{
        unsigned int i;

        if (fd != 3 || fail_write || n > 2048U - file_size)
                return -1;
        for (i = 0U; i < n; ++i)
                file_words[file_size++] = words[i];
        return 0;
}

int
u_puts(int fd, const char *s)
{
        (void)s;
        if (fd == 2)
                ++warnings;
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

int
main(void)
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
        dsh_history_persistent = 1U;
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
        puts("DSH packed history, eviction, disk recall and failure: PASS");
        return 0;
}
