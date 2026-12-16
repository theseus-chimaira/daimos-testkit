/* GCC C89 client of the production DAIMOS libc allocator, rebuilt by GCC.
 * The real dsys_brk monitor veneer backs every heap expansion. */
#include <p10stdio-daimos.h>

extern void *malloc(unsigned int);
extern void free(void *);
extern void *calloc(unsigned int, unsigned int);
extern void *realloc(void *, unsigned int);
extern unsigned long dsys_brk(unsigned long);

static int
check_words_v1827(const unsigned long *p, unsigned int n, unsigned long v)
{
    unsigned int i;
    for (i = 0U; i < n; ++i)
        if (p[i] != v + (unsigned long)i)
            return 0;
    return 1;
}

int
main(void)
{
    unsigned long before, after;
    unsigned long *a, *b, *c, *d;
    unsigned int i;

    before = dsys_brk(0UL);
    if (before == (unsigned long)-1L)
        return 11;
    a = (unsigned long *)malloc(12U * sizeof(unsigned long));
    if (a == (unsigned long *)0)
        return 12;
    after = dsys_brk(0UL);
    if (after <= before)
        return 13;
    for (i = 0U; i < 12U; ++i)
        a[i] = 01000UL + (unsigned long)i;
    b = (unsigned long *)malloc(7U * sizeof(unsigned long));
    if (b == (unsigned long *)0)
        return 14;
    for (i = 0U; i < 7U; ++i)
        b[i] = 02000UL + (unsigned long)i;
    c = (unsigned long *)realloc(a, 24U * sizeof(unsigned long));
    if (c == (unsigned long *)0 ||
        !check_words_v1827(c, 12U, 01000UL) ||
        !check_words_v1827(b, 7U, 02000UL))
        return 15;
    free(b);
    free(c);
    d = (unsigned long *)calloc(9U, sizeof(unsigned long));
    if (d == (unsigned long *)0)
        return 16;
    for (i = 0U; i < 9U; ++i)
        if (d[i] != 0UL)
            return 17;
    free(d);
    a = (unsigned long *)malloc(3U * sizeof(unsigned long));
    if (a == (unsigned long *)0)
        return 18;
    free(a);
    /* Grow into a free neighbor by one word; its old next field
       becomes the new tail size. Keep another free block linked. */
    a = (unsigned long *)malloc(64U * sizeof(unsigned long));
    b = (unsigned long *)malloc(64U * sizeof(unsigned long));
    c = (unsigned long *)malloc(64U * sizeof(unsigned long));
    d = (unsigned long *)malloc(64U * sizeof(unsigned long));
    if (!a || !b || !c || !d || b != a + 66U ||
        c != b + 66U || d != c + 66U)
        return 30;
    for (i = 0U; i < 64U; ++i) {
        a[i] = 03000UL + (unsigned long)i;
        c[i] = 04000UL + (unsigned long)i;
    }
    free(b);
    free(d);
    after = dsys_brk(0UL);
    if (realloc(a, 65U * sizeof(unsigned long)) != a ||
        dsys_brk(0UL) != after ||
        !check_words_v1827(a, 64U, 03000UL))
        return 31;
    b = (unsigned long *)malloc(63U * sizeof(unsigned long));
    if (b != a + 67U)
        return 32;
    if (malloc(64U * sizeof(unsigned long)) != d ||
        dsys_brk(0UL) != after ||
        !check_words_v1827(c, 64U, 04000UL))
        return 33;
    free(a);
    free(b);
    free(c);
    free(d);
    if (printf("GCC-HEAP-V1827-PASS\n") < 0)
        return 19;
    return 0;
}
