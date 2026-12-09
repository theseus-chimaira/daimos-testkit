/* Native differential model for both heap layouts. The reference owns
 * a word occupancy array, never the implementation's free-list links. */
#include "dsh_heap.h"
#ifndef HEADER_WORDS
#error Select the live header size of the allocator under test
#endif
#define LIMIT 2048
#define SLOTS 16
static kword_t arena[4096], floor_word, current, peak;
static unsigned int refuse_grow, refuse_shrink, pressure;
static unsigned int occupied[LIMIT];
static int begin[SLOTS], extent[SLOTS], length[SLOTS];
static kword_t *ptr[SLOTS];
static int end;
static unsigned int random_state=12345U;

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
        /* Only shrink the free span touched by this release. */
        i=start+size;
        while(i<end && !occupied[i])++i;
        if(i==end && !refuse_shrink) {
                while(start>0 && !occupied[start-1])--start;
                end=start;
        }
}
static int model_alloc(int slot,int n,int optional)
{
        int at=0, stop, need=n+HEADER_WORDS;
        while(at<end) {
                if(occupied[at]) { ++at; continue; }
                stop=at;
                while(stop<end && !occupied[stop])++stop;
                if(stop-at>=need) {
                        if(stop-at-need<=HEADER_WORDS)need=stop-at;
                        occupy(slot,at,need);
                        return 1;
                }
                at=stop;
        }
        if(optional && need>(int)((0UL-floor_word-end)&01777UL))return 0;
        if(refuse_grow || need>LIMIT-end)return 0;
        occupy(slot,end,need);
        end+=need;
        return 1;
}
static int model_grow(int slot,int n)
{
        int at=begin[slot],need=n+HEADER_WORDS,stop=at+extent[slot];
        if(need<=extent[slot])return 1;
        while(stop<end && !occupied[stop])++stop;
        if(stop-at<need) {
                if(stop!=end || refuse_grow || need>LIMIT-at)return 0;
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
        if(current!=floor_word+end)return 1;
        for(s=0;s<SLOTS;++s)if(ptr[s]) {
                if((kword_t)(unsigned long)ptr[s]!=floor_word+begin[s]+HEADER_WORDS)return 2;
                for(i=0;i<length[s];++i)if(ptr[s][i]!=marker(s,i))return 3;
        }
        return 0;
}
/* Extend the existing allocator differential fixture with nested
 * lifetime scenarios. These measure simulated BRK extents, not a
 * DAIMOS process's native memory high-water mark. */
static int temp_lifetimes_v227(void)
{
        struct dsh_temp_mark_v227 outer,inner;
        kword_t *a,*b,*persistent,*replacement;
        kword_t baseline;
        unsigned int i;
        peak=current;
        a=dsh_heap_alloc(80U);
        b=dsh_heap_alloc(192U);
        if(!a || !b) return 20;
        baseline=peak-floor_word;
        dsh_heap_free(b);
        dsh_heap_free(a);
        if(baseline!=274U || current!=floor_word) return 21;

        peak=current;
        dsh_temp_mark_v227(&outer);
        a=dsh_temp_alloc_v227(80U);
        if(!a) return 22;
        for(i=0;i<80U;++i) a[i]=marker(0,i);
        dsh_temp_mark_v227(&inner);
        b=dsh_temp_alloc_v227(192U);
        if(!b || peak-floor_word!=275U) return 23;
        for(i=0;i<192U;++i) b[i]=marker(1,i);
        dsh_temp_rewind_v227(&inner);
        for(i=0;i<80U;++i) if(a[i]!=marker(0,i)) return 24;
        dsh_temp_rewind_v227(&outer);
        if(current!=floor_word) return 25;

        /* A persistent allocation blocks in-place growth. Rewind
         * must leave that object alive, even across nested scopes. */
        dsh_temp_mark_v227(&outer);
        a=dsh_temp_alloc_v227(80U);
        persistent=dsh_heap_alloc(12U);
        if(!a || !persistent) return 26;
        for(i=0;i<80U;++i) a[i]=marker(0,i);
        for(i=0;i<12U;++i) persistent[i]=marker(2,i);
        if(dsh_temp_grow_v227(a,128U)) return 27;
        replacement=dsh_temp_alloc_v227(128U);
        if(!replacement) return 28;
        for(i=0;i<80U;++i) replacement[i]=a[i];
        dsh_temp_trim_v227(replacement,80U);
        dsh_temp_mark_v227(&inner);
        refuse_grow=1;
        if(dsh_temp_alloc_v227(192U)) return 29;
        refuse_grow=0;
        dsh_temp_rewind_v227(&inner);
        b=dsh_temp_alloc_v227(192U);
        if(!b) return 30;
        dsh_temp_rewind_v227(&inner);
        for(i=0;i<80U;++i) if(replacement[i]!=marker(0,i) ||
            a[i]!=marker(0,i)) return 31;
        dsh_temp_rewind_v227(&outer);
        for(i=0;i<12U;++i) if(persistent[i]!=marker(2,i)) return 32;
        dsh_heap_free(persistent);
        if(current!=floor_word) return 33;
        return 0;
}
kword_t __test_exit;
int main(void)
{
        int s,i,step,op,n,ok,rc,oldlen,keep;
        kword_t *a[64],before;
        floor_word=current=peak=(((kword_t)(unsigned long)arena+01777UL)&~01777UL)+900UL;
        /* 64 minimum extents: exact overhead, every payload retained. */
        for(i=0;i<64;++i) {
                a[i]=dsh_heap_alloc(1U);
                if(!a[i])return 1;
                a[i][0]=marker(i,0);
        }
        if(current!=floor_word+64U*(1U+HEADER_WORDS))return 2;
        for(i=63;i>=0;--i) {
                if(a[i][0]!=marker(i,0))return 3;
                dsh_heap_free(a[i]);
        }
        if(current!=floor_word)return 4;
        before=current;
        if(dsh_heap_alloc(0U) || dsh_heap_alloc(0777777U) ||
            dsh_heap_alloc(0400000000000UL) ||
            dsh_heap_grow(0,1U) || current!=before)return 5;
        /* Mixed first-fit, refusal, tiny residual extent, trim and grow.
         * Payload checks precede every new write. */
        for(step=0;step<640;++step) {
                s=(int)((random_next()>>5U)&017U);
                op=(int)((random_next()>>7U)&3U);
                n=1+(int)((random_next()>>4U)&037U);
                refuse_grow=(random_next()>>9U)%7U==0U;
                refuse_shrink=(random_next()>>10U)%5U==0U;
                if(!ptr[s]) {
                        ok=model_alloc(s,n,0);
                        ptr[s]=dsh_heap_alloc(n);
                        if((ptr[s]!=0)!=ok)return 6;
                        if(ok) {
                                length[s]=n;
                                for(i=0;i<n;++i)ptr[s][i]=marker(s,i);
                        }
                } else if(op==0) {
                        release(begin[s],extent[s]);
                        dsh_heap_free(ptr[s]);ptr[s]=0;
                } else if(op==1) {
                        oldlen=length[s];
                        ok=model_grow(s,n);
                        if((dsh_heap_grow(ptr[s],n)!=0)!=ok)return 7;
                        if(ok && n>oldlen) {
                                for(i=0;i<oldlen;++i)if(ptr[s][i]!=marker(s,i))return 8;
                                for(i=oldlen;i<n;++i)ptr[s][i]=marker(s,i);
                                length[s]=n;
                        }
                } else {
                        keep=n+HEADER_WORDS;
                        if(extent[s]-keep>HEADER_WORDS) {
                                release(begin[s]+keep,extent[s]-keep);
                                extent[s]=keep;
                        }
                        dsh_heap_trim(ptr[s],n);
                        if(n<length[s])length[s]=n;
                }
                rc=verify();if(rc)return 10+rc;
        }
        refuse_grow=refuse_shrink=0;
        for(s=0;s<SLOTS;++s)if(ptr[s]) {
                release(begin[s],extent[s]);
                dsh_heap_free(ptr[s]);ptr[s]=0;
                if(verify())return 14;
        }
        if(end) {
                /* A previously refused shrink may leave one free span. */
                n=end-HEADER_WORDS;
                if(n<1 || !model_alloc(0,n,0))return 15;
                ptr[0]=dsh_heap_alloc(n);
                if(!ptr[0] || current!=floor_word+end)return 16;
                release(begin[0],extent[0]);
                dsh_heap_free(ptr[0]);ptr[0]=0;
        }
        if(end || current!=floor_word)return 17;
        return temp_lifetimes_v227();
}
