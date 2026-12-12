/* Native semantic regression for the compiler's local EA/copy peephole.
 * Keep actual C pointer arithmetic, and separately exercise a live local
 * pointer, full-width arithmetic/masks, and both conditional paths.
 */
volatile int __test_exit;
static volatile unsigned int count_v103;
static volatile unsigned int value_v103;

static int __attribute__((noinline))
consume_v103(const char *p)
{
    count_v103++;
    return (unsigned char)p[0] + (unsigned char)p[1] * 2U;
}

static int __attribute__((noinline))
choose_v103(const char *p, unsigned int choose)
{
    char base[64];
    unsigned int i;

    if (choose != 0U) {
        for (i = 0U; i < 2U; ++i)
            base[i] = p[i] + 1;
    }
    return consume_v103(choose != 0U ? base : p);
}

static int __attribute__((noinline))
live_v103(const char *p, unsigned int choose)
{
    char base[64];
    int result;

    base[0] = p[0] + 2;
    base[1] = p[1] + 2;
    result = consume_v103(choose != 0U ? base : p);
    value_v103 = (unsigned char)base[0];
    return result + (unsigned char)base[1];
}

static unsigned int __attribute__((noinline))
full_v103(unsigned int x, unsigned int y)
{
    unsigned int z = x + y;
    value_v103 = z;
    return z & 0777777U;
}

int main(void)
{
    static const char s[2] = { 7, 11 };

    if (choose_v103(s, 0U) != 29)
        return 1;
    if (choose_v103(s, 1U) != 32)
        return 2;
    if (live_v103(s, 0U) != 42 || value_v103 != 9U)
        return 3;
    if (live_v103(s, 1U) != 48 || value_v103 != 9U)
        return 4;
    if (full_v103(0123456777777U, 2U) != 1U
        || value_v103 != 0123457000001U)
        return 5;
    if (count_v103 != 4U)
        return 6;
    return 0;
}
