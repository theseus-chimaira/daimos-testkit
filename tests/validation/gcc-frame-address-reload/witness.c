/* Native PDP-10 word pointers must not inherit the AC17 pushdown count. */
typedef unsigned long W;
extern W test(W seed);
static W *addresses[4];
static W seed_value;
static unsigned int calls, bad;

W observe(W *p, W arg)
{
        unsigned int i = calls & 3U;
        W seed = seed_value;
        W first = 3UL * seed + 7UL * i + 1UL;
        W expected = calls < 4U ? seed + 3UL * i + 1UL : first + seed;
        unsigned int j;

        if (((W)p >> 18U) != 0UL || p[0] != seed + 3UL * i ||
            p[1] != expected || arg != (calls < 4U ? seed + i : first))
                bad = 1U;
        if (calls < 4U) {
                for (j = 0U; j < i; ++j)
                        if (p == addresses[j] || p == addresses[j] + 1 ||
                            p + 1 == addresses[j])
                                bad = 2U;
                addresses[i] = p;
        } else if (p != addresses[i]) {
                bad = 3U;
        }
        ++calls;
        return p[0] + p[1] + arg;
}

int main(void)
{
        W result;
        unsigned int i;
        for (i = 0U; i < 2U; ++i) {
                seed_value = 13UL + 64UL * i;
                calls = 0U;
                bad = 0U;
                result = test(seed_value);
                if (bad != 0U) return (int)bad;
                if (calls != 8U || result != 32UL * seed_value + 110UL)
                        return 4;
        }
        return 0;
}
