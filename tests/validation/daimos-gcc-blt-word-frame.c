/* C89 word-aligned BLT regression: whole-word stack and global arrays.
 * Numeric multiples of object size do not prove that an address is a
 * byte displacement.  Every assignment must copy the correct four words.
 */
struct quad { unsigned long a, b, c, d; };
static struct quad global_src[2];
static struct quad global_dst[2];
volatile unsigned int fail_id;

static int
check(const struct quad *p, unsigned long value)
{
    return p->a == value && p->b == value + 1UL &&
           p->c == value + 2UL && p->d == value + 3UL;
}

int
main(void)
{
    struct quad local[2];
    unsigned int i;
    struct quad *g;

    fail_id = 0U;
    if (sizeof(struct quad) != 4U * sizeof(unsigned long))
        { fail_id = 1U; return 1; }
    for (i = 0U; i < 2U; ++i) {
        g = &global_src[i];
        g->a = (unsigned long)i + 0100UL;
        g->b = g->a + 1UL;
        g->c = g->a + 2UL;
        g->d = g->a + 3UL;
    }

    global_dst[1] = global_src[1];
    if (!check(&global_dst[1], 0101UL))
        { fail_id = 2U; return 2; }
    local[1] = global_src[1];
    if (!check(&local[1], 0101UL))
        { fail_id = 3U; return 3; }
    local[0] = local[1];
    if (!check(&local[0], 0101UL))
        { fail_id = 4U; return 4; }
    global_dst[0] = local[0];
    if (!check(&global_dst[0], 0101UL))
        { fail_id = 5U; return 5; }
    local[1] = global_dst[1];
    if (!check(&local[1], 0101UL))
        { fail_id = 6U; return 6; }
    global_src[1].a = 0777UL;
    if (!check(&local[1], 0101UL) ||
        !check(&global_dst[0], 0101UL))
        { fail_id = 7U; return 7; }
    return 0;
}
