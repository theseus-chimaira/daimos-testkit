#include "regsix-internal.h"

/* Host reference for the native LIBC assembly primitive. */
int u_s6_find(const kword_t *src,unsigned int len,
              unsigned int first,unsigned int digit)
{
    for (;first<len;++first)
        if (RX_DIGIT(src,first)==digit) return (int)first;
    return -1;
}
