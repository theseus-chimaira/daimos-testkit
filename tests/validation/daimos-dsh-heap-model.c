/* Native differential model for both heap layouts. The reference owns
 * a word occupancy array, never the implementation's free-list links. */
/* Include the unchanged allocator to obtain its actual reserve geometry.
 * The mapped fixture supplies backing RAM for the exclusive BSS marker,
 * the initial stack gap and a simulated BRK arena. */
#include "dsh_heap.h"
#include "dsh_heap.c"
#if DSH_MINIMAL_PROFILE || defined(DSH_HEAP_PADDING)
kword_t dsh_heap_padding[6144];
#define LOWER dsh_heap_padding
#define ARENA dsh_heap_padding
#else
static kword_t arena[4096];
#define LOWER dsh_heap_reserve
#define ARENA arena
#endif
#define HEADER_WORDS 1
#define LIMIT 2048
#define MAX_RESERVE 2048
#define SLOTS 16
#define R reserve_words
static int reserve_words;
static kword_t floor_word, current, peak;
kword_t __test_exit;
static unsigned int refuse_grow, refuse_shrink, pressure;
static unsigned int occupied[LIMIT+MAX_RESERVE];
static int begin[SLOTS], extent[SLOTS], length[SLOTS];
static kword_t *ptr[SLOTS];
static int end;
static unsigned int random_state=12345U;
/* Report the existing model's BRK peak, not a whole-shell measurement. */
kword_t heap_peak_words;
kword_t heap_refusals;


kword_t dsys_brk(kword_t request)
{
        if(!request)return current;
        if(request<floor_word || request>floor_word+LIMIT ||
            (request<current && refuse_shrink) ||
            (request>current && refuse_grow))return (kword_t)-1L;
        current=request;
        if(current>peak)peak=current;
        return current;
}
void dsh_history_discard(void) { ++pressure; }
static unsigned int random_next(void)
{
        random_state=(random_state*25173U+13849U)&0777777U;
        return random_state;
}
static void occupy(int slot,int start,int size)
{
        int i;
        begin[slot]=start;
        extent[slot]=size;
        for(i=start;i<start+size;++i)occupied[i]=(unsigned int)slot+1U;
}
static void release(int start,int size)
{
        int i;
        for(i=start;i<start+size;++i)occupied[i]=0;
        if(start<R) return;
        /* Only shrink the free span touched by this release. */
        i=start+size;
        while(i<end && !occupied[i])++i;
        if(i==end && !refuse_shrink) {
                while(start>R && !occupied[start-1])--start;
                end=start;
        }
}
static int model_alloc(int slot,int n,int optional)
{
        int pool,at,stop,bound,need=n+HEADER_WORDS;
#if !DSH_ENABLE_HISTORY
        (void)optional;
#endif
        for(pool=0;pool<2;++pool) {
                at=pool?R:0;
                bound=pool?end:R;
                while(at<bound) {
                        if(occupied[at]) { ++at; continue; }
                        stop=at;
                        while(stop<bound && !occupied[stop])++stop;
                        if(stop-at>=need) {
                                if(stop-at-need<=HEADER_WORDS)need=stop-at;
                                occupy(slot,at,need);
                                return 1;
                        }
                        at=stop;
                }
        }
#if DSH_ENABLE_HISTORY
        if(optional && need>(int)((0UL-floor_word-end+R)&01777UL))
                return 0;
#endif
        if(refuse_grow || need>LIMIT+R-end)return 0;
        occupy(slot,end,need);
        end+=need;
        return 1;
}
static int model_grow(int slot,int n)
{
        int at=begin[slot],need=n+HEADER_WORDS,stop=at+extent[slot];
        int bound=at<R?R:end;
        if(need<=extent[slot])return 1;
        while(stop<bound && !occupied[stop])++stop;
        if(stop-at<need) {
                if(at<R || stop!=end || refuse_grow || need>LIMIT+R-at)return 0;
                end=stop=at+need;
        }
        if(stop-at-need<=HEADER_WORDS)need=stop-at;
        occupy(slot,at,need);
        return 1;
}
static kword_t marker(int slot,int i)
{
        return 012345670000UL+((kword_t)slot<<6U)+(unsigned int)i;
}
static int verify(void)
{
        int s,i;
        if(current!=floor_word+end-R)return 1;
        for(s=0;s<SLOTS;++s)if(ptr[s]) {
                if((kword_t)(unsigned long)ptr[s]!=(begin[s]<R?(kword_t)(unsigned long)LOWER+begin[s]:floor_word+begin[s]-R)+HEADER_WORDS)return 2;
                for(i=0;i<length[s];++i)if(ptr[s][i]!=marker(s,i))return 3;
        }
        return 0;
}
int main(void)
{
        int s,i,step,op,n,ok,rc,oldlen,optional;
        kword_t *a[64],before,*anchor;
        floor_word=(((kword_t)(unsigned long)ARENA+01777UL)&~01777UL)+900UL;
#if DSH_MINIMAL_PROFILE || defined(DSH_HEAP_PADDING)
#ifdef DSH_TEST_SMALL_GAP
        /* Smallest gap that fits the mixed model's anchor and 64 blocks. */
        floor_word=(kword_t)(unsigned long)LOWER+130UL;
#endif
        floor_word+=02000UL;
        R=(int)(floor_word-02000UL-(kword_t)(unsigned long)LOWER);
#else
        R=DSH_RESERVE_WORDS;
#endif
        if(R<130 || R>MAX_RESERVE ||
            (kword_t)(unsigned long)LOWER+R>=floor_word)
                return 27;
        current=peak=floor_word;
        end=R;
        /* 64 minimum extents: exact overhead, every payload retained. */
        for(i=0;i<64;++i) {
                a[i]=dsh_heap_alloc(1U);
                if(a[i]!=LOWER+2*i+1)return 1;
                a[i][0]=marker(i,0);
        }
        if(current!=floor_word)return 2;
        for(i=63;i>=0;--i) {
                if(a[i][0]!=marker(i,0))return 3;
                dsh_heap_free(a[i]);
        }
        if(current!=floor_word)return 4;
        before=current;
        if(dsh_heap_alloc(0U) || dsh_heap_alloc(0777777U) ||
            dsh_heap_alloc(0400000000000UL) ||
            dsh_heap_grow(0,1U) || current!=before)return 5;
#if DSH_ENABLE_HISTORY
        if(dsh_heap_try(0777777U) || current!=before)return 5;
#endif
        anchor=dsh_heap_alloc(R-129U);
        if(anchor!=LOWER+1U)return 23;
        for(i=0;i<R-129U;++i)anchor[i]=marker(31,i);
        for(i=0;i<R-128;++i)occupied[i]=SLOTS+1U;
        /* Mixed placement, refusal, tiny residual extent and grow.
         * Former trim operations now exercise grow; trim was retired.
         * Payload checks precede every new write. */
        for(step=0;step<640;++step) {
                s=(int)((random_next()>>5U)&017U);
                op=(int)((random_next()>>7U)&3U);
                n=1+(int)((random_next()>>4U)&037U);
                refuse_grow=(random_next()>>9U)%7U==0U;
                refuse_shrink=(random_next()>>10U)%5U==0U;
                if(!ptr[s]) {
                        optional=0;
#if DSH_ENABLE_HISTORY
                        optional=op==0;
#endif
                        ok=model_alloc(s,n,optional);
#if DSH_ENABLE_HISTORY
                        ptr[s]=optional ? dsh_heap_try(n) : dsh_heap_alloc(n);
#else
                        ptr[s]=dsh_heap_alloc(n);
#endif
                        if((ptr[s]!=0)!=ok)return 6;
                        if(!ok) ++heap_refusals;
                        if(ok) {
                                length[s]=n;
                                for(i=0;i<n;++i)ptr[s][i]=marker(s,i);
                        }
                } else if(op==0) {
                        release(begin[s],extent[s]);
                        dsh_heap_free(ptr[s]);ptr[s]=0;
                } else {
                        oldlen=length[s];
                        ok=model_grow(s,n);
                        if((dsh_heap_grow(ptr[s],n)!=0)!=ok)return 7;
                        if(!ok) ++heap_refusals;
                        if(ok && n>oldlen) {
                                for(i=0;i<oldlen;++i)if(ptr[s][i]!=marker(s,i))return 8;
                                for(i=oldlen;i<n;++i)ptr[s][i]=marker(s,i);
                                length[s]=n;
                        }
                }
                rc=verify();if(rc)return 10+rc;
        }
        refuse_grow=refuse_shrink=0;
        for(s=0;s<SLOTS;++s)if(ptr[s]) {
                release(begin[s],extent[s]);
                dsh_heap_free(ptr[s]);ptr[s]=0;
                if(verify())return 14;
        }
        if(end>R) {
                /* A previously refused shrink may leave one free span. */
                n=end-R-HEADER_WORDS;
                if(n<1 || !model_alloc(0,n,0))return 15;
                ptr[0]=dsh_heap_alloc(n);
                if(!ptr[0] || current!=floor_word+end-R)return 16;
                release(begin[0],extent[0]);
                dsh_heap_free(ptr[0]);ptr[0]=0;
        }
        if(end!=R || current!=floor_word)return 17;
        heap_peak_words=peak-floor_word;
        for(i=0;i<R-129U;++i)if(anchor[i]!=marker(31,i))return 24;
        dsh_heap_free(anchor);
        anchor=dsh_heap_alloc(R-1U);
        if(anchor!=LOWER+1U)return 25;
        /* Short free terminal extent must remain intact on refused growth.
         * On permitted growth it can be extended in the tail variant. */
        ptr[0]=dsh_heap_alloc(9U);
        if(!ptr[0])return 18;
        refuse_shrink=1;
        dsh_heap_free(ptr[0]);
        before=current;
        refuse_grow=1;
        if(dsh_heap_alloc(19U) || current!=before)return 19;
        refuse_grow=0;
        ptr[0]=dsh_heap_alloc(19U);
        if(!ptr[0])return 20;
        if(current!=floor_word+30U)return 21;
        refuse_shrink=0;
        dsh_heap_free(ptr[0]);
        if(current!=floor_word)return 22;
        dsh_heap_free(anchor);
        anchor=dsh_heap_alloc(R-1U);
        if(anchor!=LOWER+1U)return 26;
        dsh_heap_free(anchor);
        return 0;
}
