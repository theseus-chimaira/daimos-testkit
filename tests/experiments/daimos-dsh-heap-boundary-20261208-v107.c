/* Native allocation boundary cases, parameterized by live header size.
 * These checks use the public heap interface and an actual word arena. */
#include "dsh_heap.h"
#ifndef HEADER_WORDS
#error Select allocator layout
#endif
#define H HEADER_WORDS
static kword_t arena[4096], floor_word, current;
static kword_t *cache;
static unsigned int pressure, refuse_shrink, refuse_grow, refuse_query;

kword_t dsys_brk(kword_t request)
{
        if(!request)return refuse_query ? (kword_t)-1L : current;
        if(request<floor_word || request>floor_word+2048UL ||
            (request<current && refuse_shrink) ||
            (request>current && refuse_grow))return (kword_t)-1L;
        current=request;
        return current;
}
void dsh_history_discard(void)
{
        kword_t *p=cache;
        ++pressure;
        cache=0;
        dsh_heap_free(p);
}
int main(void)
{
        kword_t *a,*b,*c,*d,*e,*x,*y,before;
        unsigned int i;
        floor_word=current=(((kword_t)(unsigned long)arena+01777UL)&~01777UL)+900UL;
        if(dsh_heap_try(200U) || current!=floor_word || pressure)return 1;
        cache=dsh_heap_try(100U);
        if(!cache || current!=floor_word+100U+H)return 2;
        a=dsh_heap_alloc(100U);
        if(!a || cache || pressure!=1U || current!=floor_word+100U+H)return 3;
        dsh_heap_free(a);
        if(current!=floor_word)return 4;
        /* Cache is before the growing block: release and retry at page edge. */
        cache=dsh_heap_try(8U);a=dsh_heap_alloc(100U);
        if(!cache || !a || pressure!=1U)return 5;
        a[99]=0777UL;
        if(!dsh_heap_grow(a,150U) || cache || pressure!=2U ||
            current!=floor_word+158U+2U*H || a[99]!=0777UL)return 6;
        dsh_heap_free(a);
        if(current!=floor_word)return 7;
        /* A one-word header shift overlaps the old next link. The other
         * free span must remain reachable, and the minimum free extent
         * (one payload word plus header) must remain allocatable. */
        a=dsh_heap_alloc(10U);b=dsh_heap_alloc(2U);c=dsh_heap_alloc(3U);
        d=dsh_heap_alloc(4U);e=dsh_heap_alloc(3U);
        if(!a || !b || !c || !d || !e)return 8;
        a[9]=0123UL;c[0]=0456UL;e[2]=0765UL;
        before=current;dsh_heap_free(b);dsh_heap_free(d);
        if(!dsh_heap_grow(a,11U) || current!=before || a[9]!=0123UL)return 9;
        x=dsh_heap_alloc(1U);y=dsh_heap_alloc(4U);
        if(x!=b+1U || y!=d || current!=before || c[0]!=0456UL || e[2]!=0765UL)return 10;
        dsh_heap_free(x);dsh_heap_free(y);dsh_heap_free(a);dsh_heap_free(c);dsh_heap_free(e);
        if(current!=floor_word)return 11;
        /* Refused shrink retains a usable terminal span. Failure to grow
         * through it must not unlink it or overwrite the live payload. */
        a=dsh_heap_alloc(10U);b=dsh_heap_alloc(10U);
        if(!a || !b)return 12;
        for(i=0;i<10U;++i)a[i]=012345UL+i;
        refuse_shrink=1U;dsh_heap_free(b);refuse_shrink=0U;
        before=current;refuse_grow=1U;
        if(dsh_heap_grow(a,40U) || current!=before || a[9]!=012356UL)return 13;
        refuse_grow=0U;d=dsh_heap_alloc(10U);
        if(d!=b)return 14;
        refuse_shrink=1U;dsh_heap_free(d);refuse_shrink=0U;
        if(!dsh_heap_grow(a,40U) || current!=floor_word+40U+H || a[9]!=012356UL)return 15;
        dsh_heap_free(a);
        if(current!=floor_word)return 16;
        refuse_query=1U;
        if(dsh_heap_alloc(1U) || current!=floor_word)return 17;
        refuse_query=0U;a=dsh_heap_alloc(8U);
        if(!a)return 18;
        refuse_query=1U;before=current;
        if(dsh_heap_grow(a,16U) || current!=before)return 19;
        refuse_query=0U;dsh_heap_free(a);
        if(current!=floor_word)return 20;
        /* Non-exact split: either end is allowed, but all live extents
         * must be disjoint, remaining space usable, and free coalescing
         * must restore the exact floor. Exercise both split directions. */
        a=dsh_heap_alloc(32U);b=dsh_heap_alloc(3U);
        if(!a || !b)return 21;
        b[0]=01234UL;b[2]=05670UL;before=current;
        dsh_heap_free(a);
        x=dsh_heap_alloc(10U);y=dsh_heap_alloc(20U);
        if(!x || !y || current!=before || x==y)return 22;
        for(i=0;i<10U;++i)x[i]=0100UL+i;
        for(i=0;i<20U;++i)y[i]=0200UL+i;
        for(i=0;i<10U;++i)if(x[i]!=0100UL+i)return 23;
        for(i=0;i<20U;++i)if(y[i]!=0200UL+i)return 24;
        if(b[0]!=01234UL || b[2]!=05670UL)return 25;
        dsh_heap_free(y);dsh_heap_free(x);dsh_heap_free(b);
        if(current!=floor_word)return 26;
        return 0;
}
