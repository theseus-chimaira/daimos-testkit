/* Exercise every pair of comparison outcomes and the ordinary returning
   failure callee.  An early failed check must not dereference a null
   pointer.  A successful check must not call the failure handler. */
#define NI __attribute__((noinline))
static volatile unsigned failures;
static volatile unsigned char bytes[2] = { 17, 23 };
static volatile unsigned short halves[2] = { 01234, 05670 };

static void NI failed(void)
{
    ++failures;
}

static void NI check_byte(int a, int b, int c, int d,
                          volatile unsigned char *p, int n,
                          unsigned char expected)
{
    if (a != 1 || b != 2 || c != 3 || d != 4 ||
        *p != expected || p != &bytes[n])
        failed();
}

static void NI check_half(int a, int b, int c, int d,
                          volatile unsigned short *p, int n,
                          unsigned expected)
{
    if (a != 1 || b != 2 || c != 3 || d != 4 ||
        *p != expected || p != &halves[n])
        failed();
}

int main(void)
{
    unsigned mask;
    int a, b, c, d;
    for (mask = 0; mask < 16; ++mask) {
        a = (mask & 1) ? 0 : 1;
        b = (mask & 2) ? 0 : 2;
        c = (mask & 4) ? 0 : 3;
        d = (mask & 8) ? 0 : 4;
        failures = 0;
        check_byte(a, b, c, d, mask ? 0 : bytes, 0, 17);
        if (failures != (mask != 0)) return 1;
        failures = 0;
        check_half(a, b, c, d, mask ? 0 : halves, 0, 01234);
        if (failures != (mask != 0)) return 2;
    }
    failures = 0;
    check_byte(1, 2, 3, 4, bytes, 0, 23);
    check_byte(1, 2, 3, 4, bytes, 1, 17);
    check_half(1, 2, 3, 4, halves, 0, 05670);
    check_half(1, 2, 3, 4, halves, 1, 01234);
    return failures != 4;
}
