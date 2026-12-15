/* Exercise shared error returns, including successful continuation and
   every individual failing check.  The side-effect trace is independent
   of the compiler's chosen branch layout. */
#define NI __attribute__((noinline))
static volatile unsigned bad, trace, value;

static unsigned NI sample(unsigned step)
{
    trace = (trace << 4) | step;
    return value + (step == bad);
}

static unsigned NI checks(unsigned expected)
{
    unsigned i;
    for (i = 0; i < 2; ++i) {
        if (sample(1) != expected || sample(2) != expected) return 1;
        if (sample(3) != expected) return 1;
        if (sample(4) != expected) return 1;
        if (sample(5) != expected || sample(6) != expected) return 1;
        if (sample(7) != expected) return 1;
        if (sample(8) != expected) return 1;
    }
    return 0;
}

int main(void)
{
    unsigned i, expected_trace = 0;
    value = 0123456;
    for (i = 1; i <= 8; ++i) {
        bad = i;
        trace = 0;
        expected_trace = (expected_trace << 4) | i;
        if (checks(0123456) != 1 || trace != expected_trace)
            return i;
    }
    bad = 0;
    trace = 0;
    if (checks(0123456) || trace != 0402215053170UL)
        return 9;
    return 0;
}
