/* The actual shared editor, exercised with a transcript terminal. */
#include "edcore.h"

#define CAP 18U
#define GUARD 0123456701234UL

static kword_t storage[6];
static unsigned int len, column, bad, refused, format;
static struct edcore_line line;
static struct edcore_undo undo;
static kword_t saved[6];
static int use_undo;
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
        undo.words=saved+1;undo.state=0;
        saved[0]=saved[bits==6U?4U:5U]=GUARD;
        use_undo=0;
}

static void
key(int ch)
{
        int rc;

        if (format == 6U)
                rc = edcore_s6_key_undo(&line,storage+1,&len,CAP,ch,use_undo?&undo:0);
        else
                rc = edcore_a7_key_undo(&line,storage+1,&len,CAP,ch,use_undo?&undo:0);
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

/* Navigation is a caller action; EDCORE must not mutate text or cursor. */
static int nav_key(int ch,int expected)
{
        int rc;
        if(format==6U) rc=edcore_s6_key(&line,storage+1,&len,CAP,ch);
        else rc=edcore_a7_key(&line,storage+1,&len,CAP,ch);
        return rc==expected;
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
                start(bits);
                keys("foo.bar baz\0330e");
                if (!check("foo.bar baz", 2U, 1, 0U)) return 7;
                key('e');
                if (!check("foo.bar baz", 3U, 1, 0U)) return 8;
                keys("ee");
                if (!check("foo.bar baz", 10U, 1, 0U)) return 9;
                keys("0rZ");
                if (!check("Zoo.bar baz", 0U, 1, 0U)) return 10;
                keys("r\033l");
                if (!check("Zoo.bar baz", 1U, 1, 0U)) return 11;
                keys("r\001");
                if (!check("Zoo.bar baz", 1U, 1, 1U)) return 12;
                keys("0dw");
                if (!check(".bar baz", 0U, 1, 1U)) return 13;
                keys("lcwQUX\033");
                if (!check(".QUX baz", 3U, 1, 1U)) return 14;
                keys("wCEND\033");
                if (!check(".QUX END", 7U, 1, 1U)) return 15;
                keys("bD");
                if (!check(".QUX ", 4U, 1, 1U)) return 16;
                keys("0D");
                if (!check("", 0U, 1, 1U)) return 17;
                keys("rxcCfoo\0330d\033l");
                if (!check("foo", 1U, 1, 4U)) return 18;
                start(bits);
                keys("0123456789abcdefgh\0330lllllcwZ\033");
                if (!check("01234Z", 5U, 1, 0U)) return 19;
                start(bits);
                keys("one   two!\0330dw");
                if (!check("two!", 0U, 1, 0U)) return 20;
                keys("$C?\033");
                if (!check("two?", 3U, 1, 0U)) return 21;
                if(!nav_key('k',EDCORE_NAV_PREVIOUS) ||
                    !nav_key('j',EDCORE_NAV_NEXT) ||
                    !nav_key('/',EDCORE_SEARCH_BACK) ||
                    !nav_key('?',EDCORE_SEARCH_FORWARD) ||
                    !nav_key('n',EDCORE_SEARCH_REPEAT) ||
                    !check("two?",3U,1,0U)) return 22;
                keys("rj");
                if(!check("twoj",3U,1,0U)) return 23;
                start(bits);use_undo=1;
                keys("abc\033u");
                if(!check("",0U,1,0U)) return 24;
                key('u');if(!check("",0U,1,1U)) return 25;
                keys("ifoo bar baz\0330cwNEW\033u");
                if(!check("foo bar baz",0U,1,1U)) return 26;
                keys("wCEND\033u");
                if(!check("foo bar baz",4U,1,1U)) return 27;
                keys("0dwu");
                if(!check("foo bar baz",0U,1,1U)) return 28;
                keys("0rZu");
                if(!check("foo bar baz",0U,1,1U)) return 29;
                keys("$xu");
                if(!check("foo bar baz",10U,1,1U)) return 30;
                keys("0Diu\033u");
                if(!check("",0U,1,1U)) return 31;
                start(bits);use_undo=1;
                keys("0123456789abcdefgh\0330rZr\001u");
                if(!check("0123456789abcdefgh",0U,1,1U)) return 32;
                keys("A!\033u"); /* refused full insertion must not save */
                if(!check("0123456789abcdefgh",17U,1,3U)) return 33;
                start(bits);use_undo=1;
                keys("foo bar\0330xA!\177?\033u");
                if(!check("oo bar",5U,1,0U)) return 34;
                if(saved[0]!=GUARD || saved[bits==6U?4U:5U]!=GUARD) return 35;
                start(bits);use_undo=1;
                keys("one two\0330rj\033u");
                if(!check("one two",0U,1,0U)) return 36;
                /* Empty movement and full-capacity single erasure. */
                start(bits);
                keys("\033e$wlxA");
                if (!check("",0U,0,1U)) return 37;
                keys("0123456789abcdefgh\177");
                if (!check("0123456789abcdefg",17U,0,1U)) return 38;
                /* A change beginning in whitespace must stop at the word. */
                start(bits); use_undo=1;
                keys("  foo\0330cw");
                if (!check("foo",0U,0,0U)) return 39;
                keys("X\033u");
                if (!check("  foo",0U,1,0U)) return 40;
                /* An invalid capacity must not modify the line or checkpoint. */
                if (bits == 6U) {
                        if (edcore_s6_key_undo(&line,storage+1,&len,0U,
                            'x',&undo) != -1) return 41;
                } else {
                        if (edcore_a7_key_undo(&line,storage+1,&len,0U,
                            'x',&undo) != -1) return 41;
                }
                if (!check("  foo",0U,1,0U) || undo.state != 0) return 42;



        }
        return 0;
}
