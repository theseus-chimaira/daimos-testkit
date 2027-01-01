/* Exercise actual KCC DAIMOS libc with real BRK and WRITECHAR veneers. */
#include "u.h"
#include <stdarg.h>
#include <stddef.h>
#ifndef __SIZE_TYPE__
#error Missing compiler size type
#endif
typedef char size_type_matches[sizeof(__SIZE_TYPE__) == sizeof(size_t) ? 1 : -1];
extern void *malloc(unsigned int);
extern void *calloc(unsigned int, unsigned int);
extern void *realloc(void *, unsigned int);
extern void free(void *);
extern int printf(char *, ...);

extern int vprintf(char *, va_list);
extern int sprintf(char *, char *, ...);
extern int vsprintf(char *, char *, va_list);
extern int strcmp(const char *, const char *);

static int forward_format(char *buf, char *fmt, ...)
{
    va_list ap;
    int n;
    va_start(ap, fmt);
    n = vsprintf(buf, fmt, ap);
    va_end(ap);
    return n;
}

static int forward_print(char *fmt, ...)
{
    va_list ap;
    int n;
    va_start(ap, fmt);
    n = vprintf(fmt, ap);
    va_end(ap);
    return n;
}

int main(void)
{
    unsigned char *a, *b, *c;
    unsigned int i;
    char buffer[64];
    kword_t initial = dsys_brk(0UL);
    if (initial == (kword_t)-1L) return 10;
    a = (unsigned char *)malloc(1024U);
    b = (unsigned char *)calloc(256U, 4U);
    if (!a || !b) return 11;
    for (i = 0U; i < 1024U; ++i) {
        a[i] = (unsigned char)(i & 0377U);
        if (b[i] != 0U) return 12;
    }
    c = (unsigned char *)realloc(a, 2048U);
    if (!c) return 13;
    for (i = 0U; i < 1024U; ++i)
        if (c[i] != (unsigned char)(i & 0377U)) return 14;
    free(b);
    free(c);
    /* Exercise partial-word allocations and independent adjacent blocks. */
    a = (unsigned char *)malloc(33U);
    b = (unsigned char *)calloc(3U, 17U);
    if (!a || !b) return 19;
    for (i = 0U; i < 51U; ++i)
        if (b[i] != 0U) return 20;
    for (i = 0U; i < 33U; ++i)
        a[i] = (unsigned char)(i + 0200U);
    for (i = 0U; i < 51U; ++i)
        b[i] = (unsigned char)(i + 0100U);
    for (i = 0U; i < 33U; ++i)
        if (a[i] != (unsigned char)(i + 0200U)) return 21;
    for (i = 0U; i < 51U; ++i)
        if (b[i] != (unsigned char)(i + 0100U)) return 22;
    free(a);
    free(b);
    if (sprintf(buffer, "%04d %-6s %+d", 7, "ok", -3) != 14 ||
        strcmp(buffer, "0007 ok     -3") != 0) return 16;
    if (forward_format(buffer, "%o/%x/%s", 17U, 255U, "ready") != 11 ||
        strcmp(buffer, "21/ff/ready") != 0) return 17;
    if (forward_print("%04d %-6s %+d\n", 7, "ok", -3) != 15) return 18;
    if (printf("LIBC-HEAP-PRINTF-PASS %d %s\n", 1813, "OK") != 30)
        return 15;
    return 0;
}
