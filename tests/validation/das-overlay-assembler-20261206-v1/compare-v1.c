#include "dsys.h"

int main(int argc, kword_t **argv)
{
    kword_t a[32], b[32];
    int fa, fb, na, nb, i, rc;
    if (argc != 3)
        return 2;
    fa = dsys_open(argv[1], SYS_O_RDONLY);
    fb = dsys_open(argv[2], SYS_O_RDONLY);
    if (fa < 0 || fb < 0)
        return 3;
    rc = 0;
    for (;;) {
        /* Use a one-word request so positive short reads cannot be
         * confused with differing lengths between providers. */
        na = dsys_read_words(fa, a, 1U);
        nb = dsys_read_words(fb, b, 1U);
        if (na < 0 || nb < 0 || na != nb || na > 1) {
            rc = 4;
            break;
        }
        if (na == 0)
            break;
        for (i = 0; i < na; ++i)
            if (a[i] != b[i]) {
                rc = 5;
                break;
            }
        if (rc)
            break;
    }
    if (dsys_close(fa) != 0 || dsys_close(fb) != 0)
        rc = 6;
    return rc;
}
