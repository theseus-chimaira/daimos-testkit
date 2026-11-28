/* Compile the production decoder to PDP-6 machine code and execute
** it at its actual 36-bit integer width, without the full compiler. */
#define INT int
#define PP_LO ((unsigned INT)0377777777777ULL)
#define PP_U ((unsigned INT)0400000000000ULL)
#define isdigit(c) ((c)>='0' && (c)<='9')
#include "ccphase.h"
#include "ccintlit-v63l.h"

struct test {
    char *s;
    int kind, status;
    unsigned long low, high;
};

static const struct test cases[] = {
    {"0", 0, 0, 0, 0},
    {"34359738367", 0, 0, 0377777777777UL, 0},
    {"34359738368", 3, 0, 0400000000000UL, 0},
    {"68719476735", 3, 0, 0777777777777UL, 0},
    {"68719476736", 3, KPT_INT_OVERFLOW, 0, 0},
    {"0x800000000", 1, 0, 0400000000000UL, 0},
    {"0x1000000000UL", 3, KPT_INT_OVERFLOW, 0, 0},
    {"34359738368LL", 4, 0, 0, 1},
    {"68719476736LL", 4, 0, 0, 2},
    {"9223372036854775808LL", 4, 0, 0, 02000000000UL},
    {"1180591620717411303423LL", 4, 0, 0377777777777UL, 0377777777777UL},
    {"1180591620717411303424LL", 5, 0, 0, 0400000000000UL},
    {"2361183241434822606847ULL", 5, 0, 0377777777777UL, 0777777777777UL},
    {"2361183241434822606848ULL", 5, KPT_INT_OVERFLOW, 0, 0},
    {"0x7fffffffffffffffffLLU", 5, 0, 0377777777777UL, 0777777777777UL},
    {"0x800000000000000000ULL", 5, KPT_INT_OVERFLOW, 0, 0},
    {"0b100000000000000000000000000000000000LL", 4, 0, 0, 1},
    {"0b102", 0, KPT_INT_BINDIGIT, 0, 0},
    {"09", 0, KPT_INT_OCTDIGIT, 0, 0},
    {"0777777777777UL", 3, 0, 0777777777777UL, 0},
    {"1'234U", 1, 0, 1234, 0},
    {"1UU", 1, KPT_INT_SUFFIX, 1, 0}
};

volatile int failed_case;
int main(void)
{
    struct kpt_int_v63l lit;
    int i;
    for (i=0;i<sizeof(cases)/sizeof(cases[0]);++i) {
        failed_case=i+1;
        int_literal_v63l(cases[i].s, &lit);
        if (lit.kind != cases[i].kind) return 1;
        if (lit.status != cases[i].status) return 2;
        if ((unsigned INT)lit.word[0] != cases[i].low) return 3;
        if ((unsigned INT)lit.word[1] != cases[i].high) return 4;
    }
    failed_case=0;
    return 0;
}
