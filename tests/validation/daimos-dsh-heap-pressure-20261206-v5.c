/* Native PDP-6 test of the production allocator with a simulated BRK.
 * Logical addresses and word pointer arithmetic are native, not host bytes.
 */
#include "dsh_heap.h"

static kword_t arena[4096];
static kword_t floor_word, current;
static kword_t *cache;
static unsigned int pressure, page_growth, refuse_shrink;

kword_t
dsys_brk(kword_t request)
{
        if (request == 0UL)
                return current;
        if (request < floor_word || request > floor_word + 2048UL)
                return (kword_t)-1L;
        if (request < current && refuse_shrink)
                return (kword_t)-1L;
        if (((request + 01777UL) & ~01777UL) >
            ((current + 01777UL) & ~01777UL))
                ++page_growth;
        current = request;
        return current;
}

void
dsh_history_discard(void)
{
        kword_t *p;

        ++pressure;
        p = cache;
        cache = 0;
        dsh_heap_free(p);
}

int
main(void)
{
        kword_t base;
        kword_t *a, *b, *c;

        base = ((kword_t)(unsigned long)arena + 01777UL) & ~01777UL;
        floor_word = current = base + 900UL;
        if (dsh_heap_try(200U) != 0 || current != floor_word ||
            page_growth != 0U || pressure != 0U)
                return 1;
        cache = dsh_heap_try(100U);
        if (cache == 0 || current != floor_word + 102UL)
                return 2;
        a = dsh_heap_alloc(100U);
        if (a == 0 || cache != 0 || pressure != 1U ||
            page_growth != 0U || current != floor_word + 102UL)
                return 3;
        a[99] = 0123456UL;
        dsh_heap_free(a);
        if (current != floor_word)
                return 4;

        a = dsh_heap_try(20U);
        b = dsh_heap_alloc(20U);
        c = dsh_heap_alloc(10U);
        if (a == 0 || b == 0 || c == 0)
                return 5;
        c[0] = 0765432UL;
        dsh_heap_free(b);
        dsh_heap_free(a);
        b = dsh_heap_try(40U);
        if (b != a || c[0] != 0765432UL)
                return 6;
        dsh_heap_free(c);
        dsh_heap_free(b);
        if (current != floor_word)
                return 7;

        a = dsh_heap_alloc(8U);
        if (a == 0)
                return 8;
        refuse_shrink = 1U;
        dsh_heap_free(a);
        if (current != floor_word + 10UL || dsh_heap_try(8U) != a)
                return 9;
        refuse_shrink = 0U;
        dsh_heap_free(a);
        if (current != floor_word)
                return 10;

        a = dsh_heap_alloc(200U);
        if (a == 0 || page_growth != 1U || pressure != 2U)
                return 11;
        dsh_heap_free(a);
        if (current != floor_word)
                return 12;
        return 0;
}
