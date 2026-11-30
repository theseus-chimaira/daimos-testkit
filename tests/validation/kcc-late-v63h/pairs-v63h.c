/* Exercise the actual final pair matcher, with no allocator stubs. */
#define EXT
#include "cc.h"
#include "ccgen.h"
#include "cclate-v63h.h"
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
    puts("PASS final pairs: seven rules, overlap, skip slots and target gates");
    return 0;
}
