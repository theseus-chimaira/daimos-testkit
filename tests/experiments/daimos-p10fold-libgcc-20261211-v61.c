/* Exercise the software double arithmetic runtime on PDP-6 and KA10. */
volatile double left_v61, right_v61, result_v61;
unsigned long __test_exit;
int main(void)
{
        left_v61 = 6.0;
        right_v61 = 2.0;
        result_v61 = left_v61 * right_v61;
        if (result_v61 != 12.0) return 1;
        result_v61 = left_v61 / right_v61;
        if (result_v61 != 3.0) return 2;
        left_v61 = -3.0;
        right_v61 = 0.5;
        result_v61 = left_v61 * right_v61;
        if (result_v61 != -1.5) return 3;
        result_v61 = left_v61 / right_v61;
        if (result_v61 != -6.0) return 4;
        left_v61 = 0.0;
        result_v61 = left_v61 * right_v61;
        if (result_v61 != 0.0) return 5;
        result_v61 = left_v61 / right_v61;
        if (result_v61 != 0.0) return 6;
        return 0;
}
