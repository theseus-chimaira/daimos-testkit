/* Exercise the actual command entry with short native-word transfers. */
#include <stdio.h>
#include <string.h>
#include "cmd.h"
#include "cat_stream-v20261212-1.h"

#define CAP 2048U
#define NF 3U
static kword_t in[NF][CAP], out[CAP];
static unsigned int len[NF], pos[NF], count, closed[NF], opened;
static int tty, fail_read, fail_write, fail_close, redirect_error;
static kword_t errwords[64];
static unsigned int errcount;
static char display[CAP * 6U], errors[512];
static unsigned int shown, errlen;

int dsys_open(kword_t *p, unsigned int mode)
{
        (void)mode;
        ++opened;
        if (u_s6_eq(p, "A")) return 3;
        if (u_s6_eq(p, "B") || u_s6_eq(p, "-B")) return 4;
        return -1;
}

int dsys_close(int fd)
{
        unsigned int i;
        i = fd == 0 ? 0U : (unsigned int)(fd - 2);
        if (i >= NF) return -1;
        ++closed[i];
        return fd == fail_close ? -1 : 0;
}

int dsys_read_words(int fd, kword_t *buf, unsigned int n)
{
        unsigned int i, j;
        i = fd == 0 ? 0U : (unsigned int)(fd - 2);
        if (i >= NF || fd == fail_read) return -1;
        if (n > 3U) n = 3U;
        if (n > len[i] - pos[i]) n = len[i] - pos[i];
        for (j = 0; j < n; ++j) buf[j] = in[i][pos[i]++];
        return (int)n;
}

int dsys_write_words(int fd, kword_t *buf, unsigned int n)
{
        unsigned int i;
        if (fd == 2 && redirect_error && errcount + n <= 64U) {
                for (i = 0; i < n; ++i) errwords[errcount++] = buf[i];
                return (int)n;
        }
        if (fd != 1 || tty || fail_write || count + n > CAP) return -1;
        if (n > 2U) n = 2U;
        for (i = 0; i < n; ++i) out[count++] = buf[i];
        return (int)n;
}

int dsys_writechar(int fd, int ch)
{
        if (fd == 2 && errlen + 1U < sizeof(errors)) {
                errors[errlen++] = (char)ch;
                return 0;
        }
        if (fd != 1 || !tty || fail_write || shown + 1U >= sizeof(display))
                return -1;
        display[shown++] = (char)ch;
        return 0;
}

int dsys_procctl(unsigned int op, unsigned int arg)
{
        (void)op;
        return (tty && arg == 1U) || (arg == 2U && !redirect_error) ? 0 : -1;
}

/* Host reference for the separately qualified native uint-s6-v1 ASM. */
void u_uint_s6(kword_t *dst, kword_t value)
{
        char digits[12], temp;
        unsigned int i, n;
        n = 0U;
        do { digits[n++] = (char)('0' + value % 10UL); value /= 10UL; }
        while (value != 0UL);
        for (i = 0; i < n / 2U; ++i) {
                temp = digits[i]; digits[i] = digits[n-1U-i];
                digits[n-1U-i] = temp;
        }
        digits[n] = 0;
        (void)u_s6_pack(dst, 3U, digits);
}

static void reset(void)
{
        memset(in, 0, sizeof(in)); memset(out, 0, sizeof(out));
        memset(len, 0, sizeof(len)); memset(pos, 0, sizeof(pos));
        memset(closed, 0, sizeof(closed));
        memset(display, 0, sizeof(display)); memset(errors, 0, sizeof(errors));
        count = shown = errlen = opened = errcount = 0U;
        tty = fail_write = redirect_error = 0; fail_read = fail_close = -1;
}

static void rec(unsigned int f, const char *s)
{
        unsigned int i, n, start;
        n = (unsigned int)strlen(s);
        start = len[f]++;
        in[f][start] = U_CAT_HEADER | n;
        for (i = 0; i < n; ++i)
                in[f][start + 1U + i / 6U] |=
                    (kword_t)(s[i] - 040) << (30U - 6U * (i % 6U));
        len[f] += (n + 5U) / 6U;
}

static int run(int argc, const char **args)
{
        kword_t storage[8][U_ARG_WORDS], *argv[8];
        struct u_io io;
        int i;
        io.in_fd = 0; io.out_fd = 1; io.err_fd = 2;
        for (i = 0; i < argc; ++i) {
                argv[i] = storage[i];
                if (u_s6_pack(argv[i], U_ARG_WORDS, args[i]) != 0) return 99;
        }
        return cmd_program_CAT(argc, argv, &io);
}

static int check_records(const char **expected, unsigned int n)
{
        unsigned int i, j, at, size;
        kword_t w;
        at = 0U;
        for (i = 0; i < n; ++i) {
                size = (unsigned int)strlen(expected[i]);
                if (at >= count || out[at++] != (U_CAT_HEADER | size)) return 1;
                for (j = 0; j < size; j += 6U) {
                        unsigned int k;
                        w = 0UL;
                        for (k = 0; k < 6U && j+k < size; ++k)
                                w |= (kword_t)(expected[i][j+k] - 040) << (30U-6U*k);
                        if (at >= count || out[at++] != w) return 1;
                }
        }
        return at != count;
}

#define CHECK(expr) do { if (!(expr)) { \
        fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #expr); return 1; \
        } } while (0)

int main(void)
{
        static const char *raw[] = {"CAT", "A", "-", "B", "-"};
        static const char *explicit_raw[] = {"CAT", "-R", "A"};
        static const char *plain[] = {"CAT"};
        static const char *six[] = {"CAT", "-6", "A"};
        static const char *format[] = {"CAT", "-BENS", "A", "B"};
        static const char *number[] = {"CAT", "-N"};
        static const char *ends[] = {"CAT", "-E"};
        static const char *blank[] = {"CAT", "-S"};
        static const char *bad[] = {"CAT", "-Z", "A"};
        static const char *conflict[] = {"CAT", "-R6", "A"};
        static const char *literal[] = {"CAT", "--", "-B"};
        static const char *missing[] = {"CAT", "MISSING", "B"};
        static const char *expected[] = {"     1 ABC$", "$", "     2 DEF$"};
        static const char *numbered[] = {"     1 ", "     2 X"};
        static const char *squeezed[] = {"", "X", "", "Y"};
        static const char *longflags[] = {"CAT", "-EEEEEEEEEEEEE"};
        static const char *badlong[] = {"CAT", "-EEEEEEEEZ"};
        static const kword_t seeds[] = {0UL, 9UL, 99UL, 99999UL,
            999999UL, 9999999999UL, 68719476734UL};
        struct u_text_reader reader;
        struct u_cat_state_v1 state;
        const char *long_expected[1];
        char longline[1002], longout[1003];
        unsigned int i, j, k;

        reset(); in[1][len[1]++] = 0777777777777UL;
        in[0][len[0]++] = 0; in[2][len[2]++] = 0123456701234UL;
        CHECK(run(5, raw) == 0 && count == 3U && out[0] == in[1][0] &&
            out[1] == 0 && out[2] == in[2][0] && closed[0] == 0U &&
            closed[1] == 1U && closed[2] == 1U);
        reset(); in[1][len[1]++] = 0777777777777UL;
        CHECK(run(3, explicit_raw) == 0 && count == 1U && out[0] == in[1][0]);
        reset(); in[0][len[0]++] = 0777777777777UL;
        CHECK(run(1, plain) == 0 && count == 1U && closed[0] == 0U);
        reset(); rec(1, "ABC"); rec(1, "");
        CHECK(run(3, six) == 0 && count == len[1] &&
            memcmp(out, in[1], count * sizeof(out[0])) == 0);
        reset(); tty = 1; rec(0, "ABC");
        CHECK(run(1, plain) == 0 && strcmp(display, "ABC\r\n") == 0);
        reset(); rec(1, "ABC"); rec(1, ""); rec(2, ""); rec(2, "DEF");
        CHECK(run(4, format) == 0 && check_records(expected, 3U) == 0);
        reset(); tty = 1; rec(1, "ABC"); rec(1, ""); rec(2, ""); rec(2, "DEF");
        CHECK(run(4, format) == 0 && strcmp(display,
            "     1 ABC$\r\n$\r\n     2 DEF$\r\n") == 0);
        reset(); rec(0, ""); rec(0, "X");
        CHECK(run(2, number) == 0 && check_records(numbered, 2U) == 0);
        reset(); rec(0, ""); rec(0, ""); rec(0, "X"); rec(0, "");
        rec(0, ""); rec(0, "Y");
        CHECK(run(2, blank) == 0 && check_records(squeezed, 4U) == 0);
        reset(); for (i = 0; i < 1000U; ++i) longline[i] = (char)('A'+i%26U);
        longline[1000] = 0; strcpy(longout, longline); strcat(longout, "$");
        rec(0, longline); long_expected[0] = longout;
        CHECK(run(2, ends) == 0 && check_records(long_expected, 1U) == 0);
        reset(); CHECK(run(3, bad) == 1 && opened == 0U);
        reset(); redirect_error = 1;
        CHECK(run(3, bad) == 1 && errcount > 1U &&
            errwords[0] == (U_CAT_HEADER | 21U) && errlen == 0U);
        reset(); CHECK(run(3, conflict) == 1 && opened == 0U);
        reset(); tty = 1; CHECK(run(3, explicit_raw) == 1 && opened == 0U);
        reset(); rec(2, "LITERAL"); CHECK(run(3, literal) == 0 && count == len[2]);
        reset(); rec(2, "B"); CHECK(run(3, missing) == 1 && count == len[2]);
        reset(); fail_read = 3; rec(2, "B");
        CHECK(run(5, raw) == 1 && count == len[2] && strstr(errors,"INPUT FAILED"));
        reset(); fail_write = 1; rec(1,"A"); rec(2,"B");
        CHECK(run(5, raw) == 1 && opened == 1U && strstr(errors,"OUTPUT FAILED"));
        reset(); fail_close = 3; rec(1,"A");
        CHECK(run(3, six) == 1 && strstr(errors,"CLOSE FAILED"));
        reset(); in[1][len[1]++] = 2UL << 30;
        CHECK(run(3, six) == 1 && count == 0U);
        reset(); in[1][len[1]++] = U_CAT_HEADER | 100UL;
        CHECK(run(3, six) == 1 && strstr(errors,"INPUT FAILED"));
        reset(); rec(0,"A"); long_expected[0]="A$";
        CHECK(run(2,longflags)==0 && check_records(long_expected,1U)==0);
        reset(); CHECK(run(2,badlong)==1 && !opened);
        /* Prefix widths exercise every packed-word alignment. Dirty
         * padding is discarded for formatting, preserved for -6. */
        for (i=0U; i<sizeof(seeds)/sizeof(seeds[0]); ++i) {
                for (j=0U; j<16U; ++j) {
                        reset();
                        for (k=0U; k<j; ++k) longline[k]=(char)('A'+k);
                        longline[j]=0;
                        rec(1,longline);
                        if (j%6U) in[1][len[1]-1U] |=
                            (1UL << (6U*(6U-j%6U)))-1UL;
                        U_TEXT_READER_INIT_V1(&reader,3);
                        state.flags=U_CAT_N|U_CAT_E;
                        state.number=seeds[i]; state.blank=0;
                        sprintf(longout,"%6lu %s$",seeds[i]+1UL,longline);
                        long_expected[0]=longout;
                        CHECK(u_cat_format_v1(&reader,1,0,&state)==1 &&
                            check_records(long_expected,1U)==0 &&
                            state.number==seeds[i]+1UL);
                }
        }
        reset(); rec(1,"ABC"); in[1][1] |= 0777777UL;
        CHECK(run(3,six)==0 && count==len[1] && !memcmp(out,in[1],count*sizeof(out[0])));
        reset(); rec(1,"X"); U_TEXT_READER_INIT_V1(&reader,3);
        state.flags=U_CAT_N; state.number=0777777777777UL; state.blank=0;
        CHECK(u_cat_format_v1(&reader,1,0,&state)==U_TEXT_ERROR && !count);
        reset(); in[1][len[1]++]=U_CAT_HEADER|U_CAT_LENGTH_MASK;
        U_TEXT_READER_INIT_V1(&reader,3); state.flags=U_CAT_E; state.number=0; state.blank=0;
        CHECK(u_cat_format_v1(&reader,1,0,&state)==U_TEXT_ERROR && !count);
        puts("PASS CAT V20261212-3: 26 command/edge cases and 112 packed alignment cases");
        return 0;
}
