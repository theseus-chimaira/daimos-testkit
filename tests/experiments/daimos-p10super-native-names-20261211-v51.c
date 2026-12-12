/* Native71 DOBJ name and string regression. In-memory word I/O. */
#include "dobj_native.h"

kword_t __test_exit;
static kword_t input[16];
static unsigned int position, limit, calls;
static char a[72], b[72];

int dsys_read_words(int fd, kword_t *dst, unsigned int n)
{
        unsigned int i;
        ++calls;
        if (fd != 7 || n > limit - position)
                return -1;
        for (i = 0; i < n; ++i)
                dst[i] = input[position++];
        return (int)n;
}

kword_t dsys_seek(int fd, kword_t off, unsigned int whence)
{
        (void)whence;
        if (fd != 7 || off > limit)
                return (kword_t)-1;
        position = (unsigned int)off;
        return off;
}

int u_write_words_all(int fd, const kword_t *src, unsigned int n)
{
        (void)fd;
        (void)src;
        (void)n;
        return -1;
}

int u_puts(int fd, const char *s)
{
        (void)fd;
        (void)s;
        return -1;
}

int u_put_uint(int fd, kword_t v)
{
        (void)fd;
        (void)v;
        return -1;
}

int u_put_octal(int fd, kword_t v, unsigned int digits)
{
        (void)fd;
        (void)v;
        (void)digits;
        return -1;
}

static unsigned int value(unsigned int i)
{
        return 1U + ((i * 13U + 17U) % 127U);
}

static int names(unsigned int start, unsigned int len)
{
        unsigned int i, j, count = (len + 3U) / 4U;
        for (i = 0; i < 16U; ++i) {
                input[i] = 0;
                for (j = 0; j < 4U; ++j)
                        input[i] = (input[i] << 9) | (0600U | value(i*4U+j));
        }
        for (i = 0; i < sizeof(a); ++i)
                a[i] = 077;
        position = calls = 0;
        limit = count;
        if (nd_read_name(7,len,a+start) != 0 || position != count || calls != count)
                return 1;
        for (i = 0; i < len; ++i)
                if ((unsigned int)a[start+i] != value(i))
                        return 2;
        if (a[start+len] != 0 || a[start+len+1] != 077 || (start && a[start-1] != 077))
                return 3;
        if (nd_strlen(a+start) != len)
                return 4;
        for (i = 0; i < sizeof(b); ++i)
                b[i] = 077;
        nd_strcpy(b+3-start,a+start);
        if (!nd_streq(a+start,b+3-start) || b[3-start+len+1] != 077)
                return 5;
        b[3-start+len] = 1;
        b[3-start+len+1] = 0;
        if (nd_streq(a+start,b+3-start) || nd_streq(b+3-start,a+start))
                return 6;
        if (count != 0U) {
                position = calls = 0;
                limit = count-1U;
                for (i = 0; i < sizeof(a); ++i)
                        a[i] = 077;
                if (nd_read_name(7,len,a+start) != -1 || position != limit || calls != count)
                        return 7;
                for (i = 0; i < limit*4U; ++i)
                        if ((unsigned int)a[start+i] != value(i))
                                return 8;
                if (a[start+limit*4U] != 077)
                        return 9;
        }
        return 0;
}

int main(void)
{
        static const unsigned int lengths[] = {0,1,2,3,4,5,7,8,15,16,31,32,62,63};
        unsigned int start, j;
        int rc;
        for (start = 0; start < 4U; ++start)
                for (j = 0; j < sizeof(lengths)/sizeof(lengths[0]); ++j) {
                        rc = names(start,lengths[j]);
                        if (rc != 0)
                                return rc;
                }
        calls = position = 0;
        if (nd_read_name(7,64U,a) != -1 || calls != 0)
                return 10;
        /* Equality must distinguish all native nine-bit character values. */
        a[0] = (char)0777U;
        a[1] = 0;
        b[0] = (char)0377U;
        b[1] = 0;
        if (nd_streq(a,b) || nd_streq(b,a))
                return 11;
        nd_strcpy(b,a);
        if (!nd_streq(a,b) || nd_strlen(b) != 1U)
                return 12;
        return 0;
}
