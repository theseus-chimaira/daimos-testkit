/* Exercise wide division, remainder and float-to-integer conversions.
 * Volatile operands keep the calls to the selected runtime helpers. */
#define main double_fixture_v63
#include "daimos-p10fold-libgcc-20261211-v61.c"
#undef main

static volatile float f_v63;
static volatile double d_v63;
static volatile long long x_v63, y_v63;
static volatile unsigned long long ux_v63, uy_v63;

int main(void)
{
        int rc;
        rc = double_fixture_v63();
        if (rc) return rc;
        x_v63 = 1099511627783LL;
        y_v63 = 3;
        if (x_v63 / y_v63 != 366503875927LL) return 10;
        if (x_v63 % y_v63 != 2LL) return 11;
        x_v63 = -1099511627783LL;
        if (x_v63 / y_v63 != -366503875927LL) return 12;
        if (x_v63 % y_v63 != -2LL) return 13;
        ux_v63 = 1099511627783ULL;
        uy_v63 = 3;
        if (ux_v63 / uy_v63 != 366503875927ULL) return 14;
        if (ux_v63 % uy_v63 != 2ULL) return 15;
        f_v63 = 17.75f;
        d_v63 = 17.75;
        if ((int)f_v63 != 17 || (unsigned int)f_v63 != 17U) return 16;
        if ((int)d_v63 != 17 || (unsigned int)d_v63 != 17U) return 17;
        if ((long long)f_v63 != 17LL || (unsigned long long)f_v63 != 17ULL) return 18;
        if ((long long)d_v63 != 17LL || (unsigned long long)d_v63 != 17ULL) return 19;
        f_v63 = -17.75f;
        d_v63 = -17.75;
        if ((int)f_v63 != -17 || (int)d_v63 != -17) return 20;
        if ((long long)f_v63 != -17LL || (long long)d_v63 != -17LL) return 21;
        f_v63 = 1099511627776.0f;
        d_v63 = 1099511627776.0;
        if ((unsigned long long)f_v63 != 1099511627776ULL) return 22;
        if ((unsigned long long)d_v63 != 1099511627776ULL) return 23;
        return 0;
}
