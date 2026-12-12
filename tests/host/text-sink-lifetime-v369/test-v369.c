/* Reuse the existing S6REC stream fixture and short-I/O mocks. */
#define main cat_stream_main_v1814
#include "../cat-make-consolidation-v1814/test-cat-stream-v1814.c"
#undef main
#include <assert.h>

static kword_t storage[46];
static unsigned int allocated, freed, live, refuse;

kword_t *sink_alloc_v369(unsigned int words)
{
        assert(words == 44U && live == 0U);
        if (refuse) return 0;
        ++allocated;
        live = 1U;
        memset(storage, 0xff, sizeof(storage));
        storage[0] = 0123456UL;
        storage[45] = 0654321UL;
        return storage + 1U;
}

void sink_free_v369(kword_t *p)
{
        assert(live == 1U && p == storage + 1U);
        assert(storage[0] == 0123456UL && storage[45] == 0654321UL);
        live = 0U;
        ++freed;
}

int main(void)
{
        if (cat_stream_main_v1814()) return 1;
        assert(allocated == freed && live == 0U);
        reset_io();
        refuse = 1U;
        assert(u_text_sink_attach(TEST_OUT) == -2 && !live);
        assert(u_text_sink_flush() == 0 && u_text_sink_detach() == 0);
        assert(u_putc(TEST_TTY, 'A') == 0 && tty_count == 1U);
        refuse = 0U;
        assert(u_text_sink_attach(TEST_OUT) == 0 && live);
        assert(u_text_sink_attach(TEST_OUT) == -1 && live);
        assert(u_putc(TEST_OUT, 'B') == 0);
        assert(u_text_sink_detach() == 0 && !live);
        assert(output_count == 2U && output[0] == (S6_HEADER | 1UL));
        assert(output[1] == ((kword_t)('B' - 040) << 30));
        /* A failed final write must still release the owned buffer. */
        assert(u_text_sink_attach(TEST_TTY) == 0 && live);
        assert(u_putc(TEST_TTY, 'C') == 0);
        assert(u_text_sink_detach() == -1 && !live);
        assert(u_text_sink_detach() == 0 && allocated == freed);
        puts("PASS V369: dynamic sink refusal, ownership, guards, detach and failed write");
        return 0;
}
