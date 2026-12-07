/* Native word-addressed allocator tests, with explicit BRK failures. */
#include "dsh_heap.h"

static kword_t arena[4096];
static kword_t floor_word, current, peak;
static kword_t *cache;
static unsigned int pressure, refuse_shrink, refuse_grow;

kword_t dsys_brk(kword_t request)
{
        if (request == 0UL) return current;
        if (request < floor_word || request > floor_word + 2048UL ||
            (request < current && refuse_shrink) ||
            (request > current && refuse_grow)) return (kword_t)-1L;
        current = request;
        if (current > peak) peak = current;
        return current;
}
void dsh_history_discard(void)
{
        kword_t *p = cache;
        ++pressure;
        cache = 0;
        dsh_heap_free(p);
}

int main(void)
{
        kword_t base, before;
        kword_t *a, *b, *c, *d;
        unsigned int i;
        base = ((kword_t)(unsigned long)arena + 01777UL) & ~01777UL;
        floor_word = current = peak = base + 900UL;
        if (dsh_heap_grow(0, 20U)) return 1;
        a = dsh_heap_alloc(10U);
        if (!a) return 2;
        for (i=0;i<10U;++i) a[i]=012345UL+i;
        if (!dsh_heap_grow(a,40U) || current != floor_word+42UL || pressure) return 3;
        for (i=0;i<10U;++i) if(a[i]!=012345UL+i) return 4;
        if (!dsh_heap_grow(a,5U) || current != floor_word+42UL) return 5;
        refuse_grow=1U;
        if(dsh_heap_grow(a,80U) || current!=floor_word+42UL || a[9]!=012356UL) return 6;
        refuse_grow=0U;
        if(dsh_heap_grow(a,0U) || dsh_heap_grow(a,0777777U)) return 7;
        dsh_heap_free(a);
        if(current!=floor_word) return 8;

        /* Split an adjacent free block, then consume its exact remainder. */
        a=dsh_heap_alloc(10U); b=dsh_heap_alloc(20U); c=dsh_heap_alloc(10U);
        if(!a || !b || !c) return 9;
        a[0]=0123UL; c[0]=0456UL;
        before=current; dsh_heap_free(b);
        if(!dsh_heap_grow(a,11U) || current!=before || a[0]!=0123UL || c[0]!=0456UL) return 10;
        if(!dsh_heap_grow(a,32U) || current!=before || c[0]!=0456UL) return 11;
        if(dsh_heap_grow(a,33U) || current!=before || c[0]!=0456UL) return 12;
        dsh_heap_free(a); dsh_heap_free(c);
        if(current!=floor_word) return 13;

        /* A two-word remainder is absorbed, and remains usable. */
        a=dsh_heap_alloc(10U); b=dsh_heap_alloc(10U); c=dsh_heap_alloc(10U);
        if(!a || !b || !c) return 14;
        dsh_heap_free(b); before=current;
        if(!dsh_heap_grow(a,20U) || !dsh_heap_grow(a,22U) || current!=before) return 15;
        dsh_heap_free(c); dsh_heap_free(a);
        if(current!=floor_word) return 16;

        /* Adjacent free tail survives a refused shrink. Failed growth
         * leaves that free-list entry and the live payload intact. */
        a=dsh_heap_alloc(10U); b=dsh_heap_alloc(10U);
        if(!a || !b) return 17;
        a[9]=0777UL; refuse_shrink=1U; dsh_heap_free(b); refuse_shrink=0U;
        before=current; refuse_grow=1U;
        if(dsh_heap_grow(a,40U) || current!=before || a[9]!=0777UL) return 18;
        refuse_grow=0U;
        d=dsh_heap_alloc(10U);
        if(d!=b) return 19;
        refuse_shrink=1U; dsh_heap_free(d); refuse_shrink=0U;
        if(!dsh_heap_grow(a,40U) || current!=floor_word+42UL || a[9]!=0777UL) return 20;
        dsh_heap_free(a);
        if(current!=floor_word) return 21;

        /* Pressure hook can release a cache directly beyond the block.
         * An intervening live allocation prevents extension. */
        a=dsh_heap_alloc(100U);
        cache=dsh_heap_try(8U);
        if(!a || !cache) return 22;
        if(dsh_heap_grow(a,150U)) return 23;
        dsh_history_discard();
        if(!dsh_heap_grow(a,150U) || current!=floor_word+152UL || pressure!=2U) return 24;
        dsh_heap_free(a);
        if(current!=floor_word) return 25;
        a=dsh_heap_alloc(10U); b=dsh_heap_alloc(10U); c=dsh_heap_alloc(10U);
        if(!a || !b || !c) return 26;
        dsh_heap_free(b);
        if(dsh_heap_grow(a,40U)) return 27;
        d=dsh_heap_alloc(10U);
        if(d!=b) return 28;
        dsh_heap_free(d); dsh_heap_free(a); dsh_heap_free(c);
        if(current!=floor_word) return 29;
        /* A mandatory tail growth crossing a page must release the
         * optional history cache once, even if it is before the block. */
        cache=dsh_heap_try(8U); a=dsh_heap_alloc(100U);
        if(!cache || !a || pressure!=2U) return 30;
        if(!dsh_heap_grow(a,150U) || cache || pressure!=3U ||
            current!=floor_word+162UL) return 31;
        dsh_heap_free(a);
        if(current!=floor_word) return 32;
        /* Trim a terminal allocation, preserving the prefix. */
        a=dsh_heap_alloc(100U);
        if(!a) return 33;
        for(i=0U;i<100U;++i) a[i]=012345UL+i;
        dsh_heap_trim(a,10U);
        if(current!=floor_word+12UL || a[9]!=012356UL) return 34;
        dsh_heap_trim(a,9U); dsh_heap_trim(a,8U);
        dsh_heap_trim(a,0U); dsh_heap_trim(a,20U);
        dsh_heap_trim(0,20U); dsh_heap_trim(a,0777777U);
        if(current!=floor_word+12UL || a[0]!=012345UL) return 35;
        dsh_heap_free(a);
        if(current!=floor_word) return 36;

        /* Interior trim coalesces with the following free block. */
        a=dsh_heap_alloc(100U); b=dsh_heap_alloc(20U); c=dsh_heap_alloc(10U);
        if(!a || !b || !c) return 37;
        a[19]=0123UL; c[0]=0456UL;
        before=current; dsh_heap_free(b); dsh_heap_trim(a,20U);
        if(current!=before || a[19]!=0123UL || c[0]!=0456UL) return 38;
        d=dsh_heap_alloc(100U);
        if(d!=a+22U || current!=before) return 39;
        dsh_heap_free(d); dsh_heap_free(c);
        if(current!=floor_word+22UL) return 40;
        dsh_heap_free(a);
        if(current!=floor_word) return 41;

        /* Refused BRK shrink leaves reusable storage, not a lost tail. */
        a=dsh_heap_alloc(100U);
        if(!a) return 42;
        a[9]=0777UL; before=current; refuse_shrink=1U;
        dsh_heap_trim(a,10U); refuse_shrink=0U;
        if(current!=before || a[9]!=0777UL) return 43;
        b=dsh_heap_alloc(88U);
        if(b!=a+12U || current!=before) return 44;
        dsh_heap_free(b);
        if(current!=floor_word+12UL || a[9]!=0777UL) return 45;
        dsh_heap_free(a);
        if(current!=floor_word) return 46;
        /* Shrink a node arena and then the adjacent token arena, as DSH
         * does before evaluation. A subsequent argv allocation fits in
         * the recovered space without another BRK increase. */
        a=dsh_heap_alloc(544U); b=dsh_heap_alloc(144U);
        if(!a || !b) return 47;
        a[101]=0777UL; b[26]=0123UL;
        dsh_heap_trim(b,27U); dsh_heap_trim(a,102U);
        if(current!=floor_word+575UL || a[101]!=0777UL || b[26]!=0123UL) return 48;
        before=current; c=dsh_heap_alloc(288U);
        if(c!=a+104U || current!=before) return 49;
        dsh_heap_free(c); dsh_heap_free(b);
        if(current!=floor_word+104UL) return 50;
        dsh_heap_free(a);
        if(current!=floor_word) return 51;
        return 0;
}
