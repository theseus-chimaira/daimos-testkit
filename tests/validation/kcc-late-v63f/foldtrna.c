/* Actual KGEN state and optimizer functions, no optimizer substitutes. */
#define main kgen_main
#include "cckgen.c"
#undef main
#include <assert.h>
#include "ccgen.h"

extern int foldtrna(PCODE *);

static void setup(int prefix)
{
    memset(codes, 0, sizeof(codes));
    mincode = 0;
    maxcode = prefix + 3;
    previous = &codes[maxcode - 1];
    if (prefix) {
        codes[0].Pop = P_MOVE;
        codes[0].Ptype = PTA_REGIS;
        codes[0].Preg = 5;
        codes[0].Pr2 = 6;
    }
    codes[prefix].Pop = P_TRN + POF_ISSKIP + POS_SKPA;
    codes[prefix].Ptype = PTA_RCONST;
    codes[prefix + 1].Pop = P_JRST;
    codes[prefix + 1].Ptype = PTA_MINDEXED + PTF_SKIPPED;
    codes[prefix + 2].Pop = P_MOVE;
    codes[prefix + 2].Ptype = PTA_REGIS;
    codes[prefix + 2].Preg = 1;
    codes[prefix + 2].Pr2 = 2;
}

int main(void)
{
    PCODE saved[4];
    int prefix;
    for (prefix = 0; prefix <= 1; ++prefix) {
        setup(prefix);
        assert(foldtrna(&codes[prefix]) == 1);
        assert(codes[prefix].Pop == P_NOP);
        assert(codes[prefix + 1].Pop == P_SKIP + POF_ISSKIP + POS_SKPA);
        assert(codes[prefix + 1].Preg == 1);
        assert(codes[prefix + 2].Pop == P_JRST);
        if (prefix) assert(codes[0].Pop == P_MOVE);
    }
    setup(1);
    codes[0].Pop = P_SKIP + POF_ISSKIP + POS_SKPE;
    memcpy(saved, codes, sizeof(saved));
    assert(foldtrna(&codes[1]) == 0);
    assert(memcmp(saved, codes, sizeof(saved)) == 0);
    setup(0);
    codes[2].Pop = P_HRLZ; /* newskip rejects this opcode. */
    memcpy(saved, codes, sizeof(saved));
    assert(foldtrna(&codes[0]) == 0);
    assert(memcmp(saved, codes, sizeof(saved)) == 0);
    puts("PASS foldtrna: empty/nonempty prefix; rejection leaves state intact");
    return 0;
}
