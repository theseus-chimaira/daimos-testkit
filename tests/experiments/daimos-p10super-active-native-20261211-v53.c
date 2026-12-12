/* Native71 DOBJ name and string regression. In-memory word I/O. */
#include "dobj.h"

kword_t __test_exit;
static kword_t input[32], output[16];
static unsigned int written, write_limit, write_calls, callback_count;
static struct nd_obj obj;
static struct nd_symbol sym;
static struct nd_reloc rel;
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
        unsigned int i;
        ++write_calls;
        if (fd != 8 || n > write_limit - written)
                return -1;
        for (i = 0; i < n; ++i)
                output[written++] = src[i];
        return 0;
}

int u_putc(int fd, int ch)
{
        (void)fd;
        (void)ch;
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

static int pack(unsigned int start, unsigned int len)
{
        unsigned int i, j, count = (len + 3U) / 4U;
        kword_t want;
        for (i = 0; i < len; ++i)
                a[start+i] = (char)(0600U | value(i));
        a[start+len] = 0;
        written = write_calls = 0;
        write_limit = count;
        if (nd_write_name(8,a+start) != 0 || written != count || write_calls != count)
                return 13;
        for (i = 0; i < count; ++i) {
                want = 0;
                for (j = 0; j < 4U; ++j) {
                        want <<= 9;
                        if (i*4U+j < len)
                                want |= value(i*4U+j);
                }
                if (output[i] != want)
                        return 14;
        }
        if (count != 0U) {
                written = write_calls = 0;
                write_limit = count-1U;
                if (nd_write_name(8,a+start) != -1 || written != count-1U || write_calls != count)
                        return 15;
        }
        return 0;
}

static int inspect(unsigned int i, const struct nd_symbol *s, void *arg)
{
        (void)arg;
        if (i != callback_count++)
                return -1;
        if (i == 0U) {
                if (s->kind != 1U || s->sec != 1U || s->value != 7UL || !nd_streq(s->name,"AB"))
                        return -1;
        } else if (s->kind != 2U || s->sec != 0U || s->value != 0UL || !nd_streq(s->name,"XYZPQ"))
                return -1;
        /* Current streaming iterator owns the input position. */
        return 0;
}

static int records(void)
{
        int add;
        /* Header at nonzero base, one TEXT word, two symbols, one relocation. */
        input[1] = nd_magic("DOBJ1 ");
        input[2] = 1UL << 18;
        input[3] = 2UL;
        input[4] = 1UL << 18;
        input[5] = 1UL;
        input[6] = 0;
        input[7] = (1UL << 33) | (1UL << 30) | (2UL << 18);
        input[8] = 7UL;
        input[9] = (0101UL << 27) | (0102UL << 18);
        input[10] = (2UL << 33) | (5UL << 18);
        input[11] = 0;
        input[12] = (0130UL << 27) | (0131UL << 18) | (0132UL << 9) | 0120UL;
        input[13] = 0121UL << 27;
        input[14] = (1UL << 33) | (2UL << 30) | (1UL << 27);
        input[15] = 2UL;
        input[16] = 0777777777777UL;
        limit = 17U;
        position = calls = 0;
        if (nd_obj_parse(7,1UL,&obj) != 0 || obj.base != 1UL || obj.text_words != 1UL || obj.data_words != 0 || obj.bss_words != 0 || obj.symbol_count != 2UL || obj.reloc_count != 1UL || obj.entry_symbol != 1UL || obj.text_off != 6UL || obj.symbol_off != 7UL || obj.reloc_off != 14UL || obj.object_words != 16UL)
                return 17;
        if (nd_obj_symbol(7,&obj,1U,&sym) != 0 || sym.kind != 2U || sym.sec != 0U || !nd_streq(sym.name,"XYZPQ") || nd_obj_symbol(7,&obj,2U,&sym) != -1)
                return 18;
        callback_count = 0;
        if (nd_obj_each_symbol(7,&obj,inspect,0) != 0 || callback_count != 2U)
                return 19;
        if (nd_obj_reloc(7,&obj,0U,&rel) != 0 || rel.loc_sec != 1U || rel.type != 2U || rel.target_sec != 1U || rel.offset != 0 || rel.symbol != 2U || rel.addend != 0777777777777UL || nd_obj_reloc(7,&obj,1U,&rel) != -1)
                return 20;
        if (nd_addend18(0777777777777UL,&add) != 0 || add != -1 || nd_addend18(0777777UL,&add) != 0 || add != 0777777 || nd_addend18(1UL<<18,&add) != -1)
                return 21;
        input[14] = 1UL << 33;
        if (nd_obj_parse(7,1UL,&obj) != -1 || nd_obj_reloc(7,&obj,0U,&rel) != -1)
                return 22;
        input[14] = (1UL << 33) | (2UL << 30);
        limit = 16U;
        if (nd_obj_parse(7,1UL,&obj) != -1)
                return 23;
        /* DOBJ3 full-word relocation, then reject a nonexistent symbol. */
        limit = 17U;
        input[1] = nd_magic("DOBJ3 ");
        input[14] = (1UL << 33) | (7UL << 30);
        input[15] = 2UL;
        if (nd_obj_parse(7,1UL,&obj) != 0 || nd_obj_reloc(7,&obj,0U,&rel) != 0 || rel.type != 7U || rel.symbol != 2UL)
                return 24;
        input[15] = 3UL;
        if (nd_obj_parse(7,1UL,&obj) != -1)
                return 25;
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
                        rc = pack(start,lengths[j]);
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
        for (j = 0; j < 64U; ++j)
                a[j] = 'A';
        a[64] = 0;
        write_calls = written = 0;
        if (nd_write_name(8,a) != -1 || write_calls != 0)
                return 16;
        return records();
}
