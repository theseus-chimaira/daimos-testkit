/* Portable C reference for the native qsort assembler implementation. */
/* Exchange two elements byte by byte in C character units. */
static void
qsort_swap(unsigned char *a, unsigned char *b, unsigned int size)
{
        unsigned char c;

        while (size-- != 0U) {
                c = *a;
                *a++ = *b;
                *b++ = c;
        }
}

/* In-place heapsort avoids recursion and auxiliary heap consumption. */
void
qsort(void *base, unsigned int count, unsigned int size,
    int (*compare)(const void *, const void *))
{
        unsigned char *bytes;
        unsigned char *parent;
        long start;
        long end;
        long root;
        long child;
        long stride = (long)size;

        if (base == 0 || compare == 0 || count < 2U || size == 0U)
                return;
        bytes = (unsigned char *)base;
        /* Use character offsets to avoid multiplying at each level.
         * Even twice the DAIMOS address space fits in a signed word. */
        start = (long)(count / 2U) * stride;
        end = (long)count * stride;
        for (;;) {
                if (start != 0) {
                        start -= stride;
                        root = start;
                        parent = bytes + root;
                } else {
                        end -= stride;
                        if (end == 0)
                                return;
                        qsort_swap(bytes, bytes + end, stride);
                        root = 0;
                        parent = bytes;
                }
                for (;;) {
                        unsigned char *selected;

                        child = root * 2 + stride;
                        if (child >= end)
                                break;
                        /* Reuse the selected child's address across both
                         * comparisons and the swap.  */
                        selected = bytes + child;
                        if (child < end - stride) {
                                unsigned char *right = selected + stride;
                                if (compare(selected, right) < 0) {
                                        child += stride;
                                        selected = right;
                                }
                        }
                        if (compare(parent, selected) >= 0)
                                break;
                        qsort_swap(parent, selected, stride);
                        root = child;
                        parent = selected;
                }
        }
}
