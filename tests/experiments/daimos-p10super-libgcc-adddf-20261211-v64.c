/* Exercise the exact Type 166 add/subtract carry and rounding paths. */
volatile double a_v64, b_v64, r_v64;
unsigned long __test_exit;
int main(void)
{
        a_v64 = 1.5; b_v64 = 1.5;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != 3.0) return 1;
        a_v64 = -1.5; b_v64 = -1.5;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != -3.0) return 2;
        a_v64 = 1.5; b_v64 = -1.5;
        r_v64 = a_v64 - b_v64;
        if (r_v64 != 3.0) return 3;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != 0.0) return 4;
        a_v64 = 1.75; b_v64 = 0.5;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != 2.25) return 5;
        r_v64 = a_v64 - b_v64;
        if (r_v64 != 1.25) return 6;
        a_v64 = 0.0;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != 0.5) return 7;
        a_v64 = 0.75; b_v64 = 0.75;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != 1.5) return 8;
        a_v64 = 1099511627776.0; b_v64 = 1099511627776.0;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != 2199023255552.0) return 9;
        a_v64 = 0.125; b_v64 = -0.375;
        r_v64 = a_v64 + b_v64;
        if (r_v64 != -0.25) return 10;
        return 0;
}
