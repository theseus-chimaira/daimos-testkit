/* Native71 output-loop regression for V50. No syscall or DSH fixture. */
unsigned long __test_exit;
int u_puts(int fd, const char *s);
int nd_put_name(int fd, const char *s);
static unsigned char text[68];
static unsigned int seen[64];
static unsigned int count, fail_at;

int u_putc(int fd, int ch)
{
        if (fd != 7 || count == fail_at || count >= 64U)
                return 1;
        seen[count++] = (unsigned int)ch;
        return 0;
}

static int check(unsigned int start, unsigned int n, unsigned int fail,
    int name)
{
        unsigned int i, expected = n < fail ? n : fail;
        int rc;
        count = 0;
        fail_at = fail;
        if (name)
                rc = nd_put_name(7, (const char *)(text + start));
        else
                rc = u_puts(7, (const char *)(text + start));
        if (rc != (fail < n ? (name ? -1 : 1) : 0) || count != expected)
                return 1;
        for (i = 0; i < expected; ++i)
                if (seen[i] != (unsigned int)text[start + i])
                        return 2;
        return 0;
}

int main(void)
{
        static const unsigned int lengths[] = {0, 1, 3, 4, 5, 15, 16, 63};
        unsigned int start, j, i, n, mode;
        for (mode = 0; mode < 2; ++mode)
                for (start = 0; start < 4; ++start)
                        for (j = 0; j < sizeof(lengths)/sizeof(lengths[0]); ++j) {
                                n = lengths[j];
                                for (i = 0; i < n; ++i)
                                        text[start+i] = (unsigned char)(1U + ((i*17U+start*7U) % (mode ? 511U : 127U)));
                                text[start+n] = 0;
                                if (check(start,n,64,0) || check(start,n,n/2,0) ||
                                    check(start,n,64,1) || check(start,n,n/2,1))
                                        return 1;
                        }
        count = 0;
        if (u_puts(7,0) != 1 || count != 0)
                return 2;
        return 0;
}
