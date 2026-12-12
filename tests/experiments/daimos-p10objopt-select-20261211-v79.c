/* Test driver for the production-shaped selection library. Input is a
 * sequence of groups: number of groups, then words/count and occurrences. */
#include <stdio.h>
#include <stdlib.h>
#include "p10objopt-select-v79.h"
int main(void)
{
        unsigned long ng, limit, saved, nodes, i, j;
        size_t nr, k;
        struct group *g;
        struct p10_rule_v79 *rules;
        int rc;
        while (scanf("%lu %lu", &ng,&limit)==2) {
                g=calloc(ng ? ng : 1,sizeof(*g)); if (!g) return 1;
                for (i=0;i<ng;++i) {
                        if (scanf("%lu %lu",&g[i].words,&g[i].count)!=2) return 2;
                        g[i].occ=calloc(g[i].count ? g[i].count : 1,sizeof(*g[i].occ));
                        if (!g[i].occ) return 1;
                        for (j=0;j<g[i].count;++j)
                                if (scanf("%d %lu %d",&g[i].occ[j].input,&g[i].occ[j].off,&g[i].occ[j].removable)!=3) return 2;
                }
                rc=p10_select_v79(g,ng,limit,&rules,&nr,&saved,&nodes);
                printf("%d %lu %lu %lu\n",rc,saved,nodes,(unsigned long)nr);
                for (k=0;k<nr;++k)
                        printf("%d %lu %d %lu %lu\n",rules[k].donor.input,rules[k].donor.off,rules[k].anchor.input,rules[k].anchor.off,rules[k].words);
                free(rules);
                for (i=0;i<ng;++i) free(g[i].occ);
                free(g); fflush(stdout);
        }
        return 0;
}
