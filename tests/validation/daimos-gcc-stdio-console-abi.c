/*
 * GCC PDP-10 variadic console ABI regression with a recording sink.
 *
 * This is a bare-metal test of calling convention and failure handling,
 * NOT an execution of the DAIMOS monitor.  The test-owned
 * dsys_writechar implementation only records arguments.  A separate
 * DAIMOS guest test must validate the real monitor WRITECHAR syscall.
 */
#include <p10stdio-daimos.h>
#include <stdarg.h>

volatile unsigned int fail_id;
static char observed[128];
static unsigned int count;
static unsigned int attempts;
static unsigned int write_limit;

int
dsys_writechar(int fd, int character)
{
    ++attempts;
    if (fd != 1 || count >= write_limit ||
        count >= sizeof(observed) - 1)
        return -1;
    observed[count++] = (char)character;
    observed[count] = 0;
    return 0;
}

static void
reset(unsigned int maximum)
{
    count = 0;
    attempts = 0;
    write_limit = maximum;
    observed[0] = 0;
}

static int
same(const char *expected)
{
    unsigned int i = 0;
    while (observed[i] == expected[i] && expected[i] != 0)
        ++i;
    return observed[i] == expected[i];
}

static void
check(int ok, unsigned int id)
{
    if (!ok) {
        fail_id = id;
        /* Returning nonzero from main gives an observable guest failure
         * through the ordinary upstream runtime, without fake abort. */
    }
}

static int
forward_vprintf(const char *fmt, ...)
{
    va_list ap;
    int n;
    va_start(ap, fmt);
    n = vprintf(fmt, ap);
    va_end(ap);
    return n;
}

int
main(void)
{
    int n;

    fail_id = 0;
    reset(127);
    n = printf("%d:%s:%04x", 27, "ok", 10U);
    check(n == 10 && same("27:ok:000a") &&
             attempts == 10U, 1);
    if (fail_id != 0)
        return 1;

    reset(127);
    n = forward_vprintf("Q%u!", 512U);
    check(n == 5 && same("Q512!") &&
             attempts == 5U, 2);
    if (fail_id != 0)
        return 2;

    reset(127);
    n = putchar('Z');
    check(n == 'Z' && same("Z") && attempts == 1U, 3);
    if (fail_id != 0)
        return 3;

    reset(127);
    n = puts("HI");
    check(n >= 0 && same("HI\n") && attempts == 3U, 4);
    if (fail_id != 0)
        return 4;

    /* The third write fails. The formatter must not keep calling
     * the sink while finishing the remaining digits/padding. */
    reset(2);
    n = printf("%08d", 42);
    check(n == -1 && count == 2U &&
             attempts == 3U && same("00"), 5);
    if (fail_id != 0)
        return 5;

    reset(0);
    n = putchar('A');
    check(n == EOF && count == 0U && attempts == 1U, 6);
    if (fail_id != 0)
        return 6;

    return 0;
}
