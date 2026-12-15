/* Host syscall fixture. Exercise the real libc and utility C sources. */
#define main native_main
#include "native_tools.c"
#undef main
#include <stdio.h>
#include <stdlib.h>

static unsigned int read_count, write_count, clock_count;

int
dsys_procctl(unsigned int op, unsigned int arg)
{
        (void)arg;
        if (op == SYS_PROCCTL_ISATTY)
                return getenv("REDIRECT") ? -1 : 0;
        if (getenv("PROC_FAIL"))
                return -1;
        if (op == SYS_PROCCTL_GETUID)
                return 42;
        if (op == SYS_PROCCTL_GETGID)
                return 7;
        if (op == SYS_PROCCTL_GETTTY)
                return getenv("DETACHED") ? SYS_TTY_DETACHED : SYS_TTY_ATTACHED(4U);
        return -1;
}

int
dsys_mkfifo(kword_t *path, unsigned int mode)
{
        if (u_s6_eq(path, "FAIL"))
                return -1;
        fprintf(stderr, "%o\n", mode);
        return 0;
}

int
dsys_symlink(kword_t *target, kword_t *path)
{
        return u_s6_eq(target, "TARGET") && u_s6_eq(path, "LINK") ? 0 : -1;
}

int
dsys_read_words(int fd, kword_t *b, unsigned int n)
{
        (void)fd;
        if (getenv("READ_FAIL") && read_count >= (unsigned int)atoi(getenv("READ_FAIL")))
                return -1;
        if (!n)
                return 0;
        if (scanf("%lo", b) != 1)
                return 0;
        ++read_count;
        return 1; /* Force short reads, including DXR headers and payloads. */
}

int
dsys_write_words(int fd, kword_t *b, unsigned int n)
{
        (void)fd;
        if (getenv("WRITE_FAIL") && write_count >= (unsigned int)atoi(getenv("WRITE_FAIL")))
                return -1;
        if (!n)
                return 0;
        printf("%012lo\n", b[0] & WORD_MASK);
        ++write_count;
        return 1; /* Force short writes. */
}

int
dsys_readchar(int fd)
{
        int ch;
        (void)fd;
        if (getenv("READ_FAIL") && read_count >= (unsigned int)atoi(getenv("READ_FAIL")))
                return -1;
        ch = getchar();
        ++read_count;
        return ch == EOF ? -2 : ch;
}

int
dsys_writechar(int fd, int ch)
{
        (void)fd;
        if (getenv("WRITE_FAIL") && write_count >= (unsigned int)atoi(getenv("WRITE_FAIL")))
                return -1;
        ++write_count;
        return putchar(ch) == EOF ? -1 : 0;
}

int
dsys_open(kword_t *p, unsigned int flags)
{
        (void)flags;
        return u_s6_eq(p, "MISSING") ? -1 : 3;
}

int
dsys_close(int fd)
{
        (void)fd;
        return getenv("CLOSE_FAIL") ? -1 : 0;
}

int
dsys_sleep(unsigned int ticks_value)
{
        fprintf(stderr, "%u\n", ticks_value);
        return 0;
}

kword_t
dsys_gettime(void)
{
        kword_t sec;
        if (getenv("TIME_FAIL"))
                return (kword_t)-1;
        sec = (getenv("MIDNIGHT") ? 86399UL : 0UL) + clock_count++;
        sec %= 86400UL;
        return ((sec / 3600UL) << 12U) | (((sec / 60UL) % 60UL) << 6U) | (sec % 60UL);
}

int
main(int argc, char **argv)
{
        kword_t packed[32][32];
        kword_t *args[32];
        int i;
        if (argc > 32)
                return 99;
        for (i = 0; i < argc; ++i) {
                args[i] = packed[i];
                if (u_s6_pack(args[i], 32U, i == 0 ? "TOOL" : argv[i]))
                        return 98;
        }
        return native_main(argc, args);
}
