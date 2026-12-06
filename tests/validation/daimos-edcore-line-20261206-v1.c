/* The actual shared editor, exercised with a transcript terminal. */
#include "edcore.h"

#define CAP 18U
#define GUARD 0123456701234UL

static kword_t storage[6];
static unsigned int len, column, bad, refused, format;
static struct edcore_line line;
static char screen[CAP + 1U];

int
u_putc(int fd, int ch)
{
        if (fd != 1)
                ++bad;
        if (ch == 010) {
                if (column == 0U)
                        ++bad;
                else
                        --column;
        } else if (column >= CAP + 1U)
                ++bad;
        else
                screen[column++] = (char)ch;
        return 0;
}

static void
start(unsigned int bits)
{
        unsigned int i;

        format = bits;
        for (i = 0U; i < 6U; ++i)
                storage[i] = 0;
        storage[0] = GUARD;
        storage[bits == 6U ? 4U : 5U] = GUARD;
        for (i = 0U; i < CAP + 1U; ++i)
                screen[i] = ' ';
        line.cursor = column = len = refused = bad = 0U;
        line.command = 0;
        line.fd = 1;
}

static void
key(int ch)
{
        int rc;

        if (format == 6U)
                rc = edcore_s6_key(&line, storage + 1, &len, CAP, ch);
        else
                rc = edcore_a7_key(&line, storage + 1, &len, CAP, ch);
        if (rc != 0)
                ++refused;
        if (line.cursor != column)
                ++bad;
}

static void
keys(const char *s)
{
        while (*s != 0)
                key(*s++);
}

static int
check(const char *s, unsigned int pos, int mode, unsigned int rejects)
{
        unsigned int i, slots, shift, ch;

        slots = 36U / format;
        if (bad != 0U || refused != rejects || line.cursor != pos ||
            line.command != mode || storage[0] != GUARD ||
            storage[format == 6U ? 4U : 5U] != GUARD)
                return 0;
        for (i = 0U; s[i] != 0; ++i) {
                if (i >= len)
                        return 0;
                ch = (unsigned int)s[i];
                if (format == 6U && ch >= 'a' && ch <= 'z')
                        ch -= 'a' - 'A';
                shift = 36U - (i % slots + 1U) * format;
                if ((unsigned int)screen[i] != ch ||
                    ((storage[1U + i / slots] >> shift) &
                    ((1UL << format) - 1UL)) +
                    (format == 6U ? 040U : 0U) != ch)
                        return 0;
        }
        if (i != len)
                return 0;
        for (; i < CAP + 1U; ++i)
                if (screen[i] != ' ')
                        return 0;
        return 1;
}

int
main(void)
{
        unsigned int bits;

        for (bits = 6U; bits <= 7U; ++bits) {
                start(bits);
                keys("abdefghijk\0330ww"); /* one word; clamp to last */
                keys("0ll i");             /* space is refused in command */
                key('c');
                if (!check("abcdefghijk", 3U, 0, 1U))
                        return 1;
                keys("\033$xhX");
                if (!check("abcdefgij", 7U, 1, 1U))
                        return 2;
                start(bits);
                keys("  foo.bar baz\0330ww");
                if (!check("  foo.bar baz", 5U, 1, 0U))
                        return 3;
                keys("wbxI!");
                if (!check("  !foobar baz", 3U, 0, 0U))
                        return 4;
                start(bits);
                keys("\033xA0123456789abcdefgh");
                key('z');                   /* full */
                keys("\033xAz");
                if (!check("0123456789abcdefgz", CAP, 0, 2U))
                        return 5;
                start(bits);
                keys("Aaz\0330aB\033X");
                if (!check("Baz", 0U, 1, 0U))
                        return 6;
        }
        return 0;
}
