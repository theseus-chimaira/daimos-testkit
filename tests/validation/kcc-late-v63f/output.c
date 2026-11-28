/* Exercise the real KOPT output code before simulated DMOVE expansion. */
#define main kopt_main
#include "cckopt.c"
#undef main

int main(int argc, char **argv)
{
    PCODE p;
    int i;
    if (argc != 3) return 2;
    out = stdout;
    outmsgs = stderr;
    optobj = atoi(argv[1]);
    tgmachuse.dmovx = atoi(argv[2]);
    asmdialect = ASM_GAS;
    for (i = 0; i < 8; ++i) {
        memset(&p, 0, sizeof(p));
        p.Pop = (i & 1) ? P_DMOVE : P_MOVE;
        p.Ptype = PTA_REGIS;
        p.Preg = 1;
        p.Pr2 = i < 4 ? 1 : 3;
        if (i >= 2 && i < 4) p.Ptype |= PTF_SKIPPED;
        if (i >= 6) p.Pop = P_MOVE + POF_ISSKIP + POS_SKPA;
        realcode(&p);
    }
    return 0;
}
