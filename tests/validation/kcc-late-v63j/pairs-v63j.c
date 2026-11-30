/* Exercise the actual final pair matcher, with no allocator stubs. */
#define EXT
#include "cc.h"
#include "ccgen.h"
#include "cclate-v63h.h"
#include "cclate-v63i.h"
#include <assert.h>
#include <string.h>

static PCODE p, q;

static void pair(int op, int ac, int ea, int op2, int ac2, int ea2)
{
    memset(&p, 0, sizeof(p));
    memset(&q, 0, sizeof(q));
    p.Pop = op; p.Preg = ac; p.Ptype = PTA_REGIS; p.Pr2 = ea;
    q.Pop = op2; q.Preg = ac2; q.Ptype = PTA_REGIS; q.Pr2 = ea2;
}

static void memory_pair(int op, int ac, int idx, int off)
{
    pair(op, ac, idx, op, ac+1, idx);
    p.Ptype = q.Ptype = PTA_MINDEXED;
    p.Poffset = off;
    q.Poffset = off+1;
}

static PCODE block[MAXCODE];

static void set(int i, int op, int reg, int mode, INT value)
{
    PCODE *p = &block[i & (MAXCODE-1)];
    memset(p, 0, sizeof(*p));
    p->Pop = op;
    p->Preg = reg;
    p->Ptype = mode;
    p->Pvalue = value;
    if (mode == PTA_REGIS) p->Pr2 = (int)value;
}

static void sign_sequence(int i, int reg, INT sign)
{
    set(i, P_TRN+POF_ISSKIP+POS_SKPE, reg, PTA_RCONST, sign);
    set(i+1, P_TRO+POF_ISSKIP+POS_SKPA, reg,
        PTA_RCONST | PTF_SKIPPED, -(sign << 1));
    set(i+2, P_AND, reg, PTV_IMMED | PTF_SKIPPED, (sign << 1)-1);
}

static void check_block(void)
{
    int i;
    for (i = 0; i < 18; ++i) {
        set(0, P_MOVE, 2, PTA_REGIS, 1);
        sign_sequence(1, 2, (INT)1 << i);
        late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
        assert(block[0].Pop == P_MOVE);
        assert(block[1].Pop == P_LSH && block[1].Pvalue == 35-i);
        assert(block[2].Pop == P_ASH && block[2].Pvalue == i-35);
        assert(block[3].Pop == P_NOP);
    }
    sign_sequence(0, 2, 0400);
    sign_sequence(3, 2, 0400);
    late_block_v63i(block, 0, 6, LATE_ALL_LIVE_V63I);
    assert(block[3].Pop == P_NOP && block[4].Pop == P_NOP &&
           block[5].Pop == P_NOP);
    sign_sequence(MAXCODE-2, 2, 0400);
    sign_sequence(MAXCODE+1, 2, 0400);
    late_block_v63i(block, MAXCODE-2, MAXCODE+4, LATE_ALL_LIVE_V63I);
    assert(block[1].Pop == P_NOP && block[2].Pop == P_NOP &&
           block[3].Pop == P_NOP);
    set(0, P_MOVE, 2, PTA_REGIS, 1);
    sign_sequence(1, 2, 0400);
    block[2].Pvalue = -3;
    late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
    assert(block[1].Pop == P_TRN+POF_ISSKIP+POS_SKPE);
    set(0, P_MOVE, 2, PTA_REGIS, 1);
    sign_sequence(1, 2, 0400);
    block[0].Ptype |= PTF_SKIPPED;
    /* A skipped copy does not make sign extension conditional. The
     * fold must still preserve the following sign extension. */
    late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_MOVE);
    set(0, P_MOVE, 2, PTA_REGIS, 1);
    set(1, P_ADD, 3, PTA_REGIS, 2);
    late_block_v63i(block, 0, 2, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_MOVE);
    set(2, P_MOVE, 2, PTV_IMMED, 7);
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_NOP && block[1].Pr2 == 1);
    set(0, P_MOVE, 2, PTV_IMMED, 6);
    set(1, P_ADD, 3, PTA_REGIS, 2);
    set(2, P_MOVE, 2, PTV_IMMED | PTF_SKIPPED, 7);
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_MOVE);
    set(2, P_MOVE, 4, PTA_REGIS, 2);
    set(3, P_MOVE, 2, PTV_IMMED, 7);
    late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_MOVE);
    set(2, P_PUSHJ, R_SP, PTA_MINDEXED, 0200);
    late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_MOVE);
    set(2, P_MOVE, 2, PTV_IMMED, 7);
    block[1].Pop |= POF_BOTH;
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_MOVE);
    set(0, P_MOVE, 2, PTV_IMMED, 6);
    set(1, P_ADD, 3, PTA_REGIS, 2);
    late_block_v63i(block, 0, 2, LATE_ALL_LIVE_V63I & ~(1U << 2));
    assert(block[0].Pop == P_NOP && block[1].Ptype == PTV_IMMED &&
           block[1].Pvalue == 6);
    puts("PASS signed extension, conservative live-out and local overwrite");
}

static void indexed(int i, int op, int reg, int idx, INT off)
{
    set(i, op, reg, PTA_MINDEXED, 0);
    block[i].Pindex = idx;
    block[i].Poffset = off;
}

static void check_address(void)
{
    /* The old index displacement is observable unless replaced. */
    set(0, P_ADD, 2, PTV_IMMED, 3);
    set(1, P_ADD, 2, PTA_REGIS, 1);
    indexed(2, P_MOVE, 4, 2, 5);
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_ADD && block[2].Poffset == 5);
    block[2].Preg = 2;
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_NOP && block[2].Poffset == 8);

    /* A skipped write is not a proof of death, but a subsequent
     * unconditional overwrite after a side-effect-free skip is. */
    set(0, P_MOVE, 2, PTA_REGIS, 1);
    set(1, P_TRN+POF_ISSKIP+POS_SKPE, 2, PTA_RCONST, 1);
    set(2, P_MOVE, 2, PTV_IMMED | PTF_SKIPPED, 4);
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_MOVE);
    set(3, P_MOVE, 2, PTV_IMMED, 8);
    late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_NOP && block[1].Preg == 1);

    set(0, P_MOVE, 2, PTA_REGIS, 1);
    set(1, P_AND, 2, PTV_IMMED, 7);
    set(2, P_CAI+POF_ISSKIP+POS_SKPN, 2, PTA_RCONST, 0);
    set(3, P_MOVE, 4, PTV_IMMED | PTF_SKIPPED, 1);
    set(4, P_MOVE, 2, PTV_IMMED, 0);
    late_block_v63i(block, 0, 5, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_NOP && block[1].Pop == P_NOP &&
           block[2].Pop == P_TRN+POF_ISSKIP+POS_SKPN &&
           block[2].Preg == 1 && block[2].Pvalue == 7);

    indexed(0, P_SETZ+POF_BOTH, 2, R_SP, -1);
    set(1, P_MOVE, 3, PTA_REGIS, 2);
    set(2, P_MOVE, 2, PTV_IMMED, 8);
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Preg == 3 && block[1].Pop == P_NOP);

    set(0, P_SETM, 2, PTA_REGIS, 1);
    indexed(1, P_PUSH, R_SP, 2, 0);
    indexed(2, P_PUSH, R_SP, 1, 1);
    set(3, P_MOVE, 2, PTV_IMMED, 8);
    late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_NOP && block[1].Pindex == 1);

    set(0, P_SETM, 2, PTA_REGIS, 1);
    indexed(1, P_MOVE, 4, 2, 0);
    indexed(2, P_MOVE, 5, 1, 1);
    set(3, P_MOVE, 2, PTV_IMMED, 8);
    late_block_v63i(block, 0, 4, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_NOP && block[1].Pindex == 1);
    set(0, P_SETM, 2, PTA_REGIS, 1);
    indexed(1, P_MOVE, 1, 2, 0);
    indexed(2, P_MOVE, 2, 1, 1);
    late_block_v63i(block, 0, 3, LATE_ALL_LIVE_V63I);
    assert(block[0].Pop == P_SETM);
    puts("PASS address folds, live index, conditional overwrite and source clobber");
}

int main(void)
{
    tgmachuse.dmovx = 1;
    pair(P_MOVE, 1, 4, P_MOVE, 2, 5);
    assert(late_pair_v63h(&p, &q) && p.Pop == P_DMOVE && q.Pop == P_NOP);
    pair(P_MOVE, 2, 1, P_MOVE, 3, 2);
    assert(!late_pair_v63h(&p, &q) && p.Pop == P_MOVE && q.Pop == P_MOVE);
    pair(P_MOVE, 1, 4, P_MOVE, 2, 5);
    q.Ptype |= PTF_SKIPPED;
    assert(!late_pair_v63h(&p, &q) && q.Pop == P_MOVE);
    pair(P_MOVE, 1, 4, P_MOVE, 2, 5);
    tgmachuse.dmovx = 0;
    assert(!late_pair_v63h(&p, &q));
    memory_pair(P_MOVE, 1, 4, 20);
    assert(late_pair_v63h(&p, &q) && p.Pop == P_DMOVE);
    memory_pair(P_MOVE, 1, 1, 20);
    assert(!late_pair_v63h(&p, &q));
    memory_pair(P_MOVEM, 1, 0, 2);
    assert(!late_pair_v63h(&p, &q));
    memory_pair(P_MOVEM, 1, 4, 20);
    assert(late_pair_v63h(&p, &q) && p.Pop == P_DMOVEM);
    tgmachuse.dmovx = 1;
    memory_pair(P_MOVE, 1, 4, 20);
    { PCODE tmp = p; p = q; q = tmp; }
#ifdef CCLATE_PAIR_EA_V66D
    /* Arbitrary indexed addresses can alias accumulator memory.
     * Preserve the scalar order on native double-transfer targets. */
    assert(!late_pair_v63h(&p, &q));
    memory_pair(P_MOVE, 1, 4, 20);
    assert(!late_pair_v63h(&p, &q));
    memory_pair(P_MOVEM, 1, 4, 20);
    assert(!late_pair_v63h(&p, &q));
    memory_pair(P_MOVE, 1, R_SP, -2);
    { PCODE tmp = p; p = q; q = tmp; }
    assert(late_pair_v63h(&p, &q) && q.Pop == P_DMOVE);
    memory_pair(P_MOVEM, 1, 0, 20);
    assert(late_pair_v63h(&p, &q) && p.Pop == P_DMOVEM);
#else
    assert(late_pair_v63h(&p, &q) && q.Pop == P_DMOVE && p.Pop == P_NOP);
#endif
    memory_pair(P_MOVE, 1, 1, 20);
    { PCODE tmp = p; p = q; q = tmp; }
    assert(!late_pair_v63h(&p, &q));
    pair(P_TLZ, 1, 0, P_TLZ, 1, 0);
    p.Ptype = q.Ptype = PTA_RCONST;
    p.Pvalue = q.Pvalue = 0400000;
    assert(late_pair_v63h(&p, &q) && q.Pop == P_NOP);
    pair(P_MOVE, 1, 4, P_AND, 1, 0);
    q.Ptype = PTV_IMMED;
    q.Pvalue = 0777777000000L;
    assert(late_pair_v63h(&p, &q) && p.Pop == P_HLLZ);
    pair(P_MOVE, 1, 4, P_LSH, 1, 0);
    q.Ptype = PTA_RCONST; q.Pvalue = 18;
    assert(late_pair_v63h(&p, &q) && p.Pop == P_HRLZ);
    memory_pair(P_MOVE, 1, 4, 20);
    q.Poffset = p.Poffset;
    q.Pop = P_ADD;
    assert(!late_pair_v63h(&p, &q) && q.Ptype == PTA_REGIS && q.Pr2 == 1);
    memory_pair(P_MOVE, 1, 1, 20);
    q.Poffset = p.Poffset;
    q.Pop = P_ADD;
    assert(!late_pair_v63h(&p, &q) && q.Ptype == PTA_MINDEXED);
    check_block();
    check_address();
    puts("PASS final pairs: seven rules, overlap, skip slots and target gates");
    return 0;
}
