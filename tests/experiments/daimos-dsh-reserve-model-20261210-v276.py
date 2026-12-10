#!/usr/bin/env python3
"""Extend V243's independent occupancy model to a fixed reserve and BRK."""
from pathlib import Path
import sys
p,q=map(Path,sys.argv[1:]);s=p.read_text();s=s.replace('#include "dsh_heap.h"','#include "dsh_heap.c"\n#define R DSH_RESERVE_V276_WORDS');s=s.replace('occupied[LIMIT]','occupied[LIMIT+R]').replace('static int end;','static int end=R;');s=s.replace('        /* Only shrink the free span touched by this release. */','        if(start<R) return;\n        /* Only shrink the free span touched by this release. */').replace('while(start>0 && !occupied[start-1])','while(start>R && !occupied[start-1])');a=s.index('static int model_alloc(');b=s.index('static kword_t marker(',a)
s=s[:a]+'''static int model_alloc(int slot,int n,int optional)
{
        int pool,at,stop,bound,need=n+HEADER_WORDS;
        (void)optional;
        for(pool=0;pool<2;++pool) {
                at=pool?R:0;
                bound=pool?end:R;
                while(at<bound) {
                        if(occupied[at]) { ++at; continue; }
                        stop=at;
                        while(stop<bound && !occupied[stop])++stop;
                        if(stop-at>=need) {
                                if(stop-at-need<=HEADER_WORDS)need=stop-at;
                                occupy(slot,stop-need,need);
                                return 1;
                        }
                        at=stop;
                }
        }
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
'''+s[b:];s=s.replace('current!=floor_word+end','current!=floor_word+end-R').replace('floor_word+begin[s]+HEADER_WORDS','(begin[s]<R?(kword_t)(unsigned long)dsh_heap_reserve_v276+begin[s]:floor_word+begin[s]-R)+HEADER_WORDS');s=s.replace('kword_t *a[64],before;','kword_t *a[64],before,*anchor;').replace('current!=floor_word+64U*(1U+HEADER_WORDS)','current!=floor_word');s=s.replace('        /* Mixed placement, refusal, tiny residual extent, trim and grow.', '''        anchor=dsh_heap_alloc(R-129U);
        if(anchor!=dsh_heap_reserve_v276+129U)return 23;
        for(i=0;i<R-129U;++i)anchor[i]=marker(31,i);
        for(i=128;i<R;++i)occupied[i]=SLOTS+1U;
        /* Mixed placement, refusal, tiny residual extent, trim and grow.''');s=s.replace('        if(end) {','        if(end>R) {').replace('n=end-HEADER_WORDS;','n=end-R-HEADER_WORDS;').replace('if(end || current!=floor_word)','if(end!=R || current!=floor_word)');s=s.replace('        /* Short free terminal extent must remain intact on refused growth.', '''        for(i=0;i<R-129U;++i)if(anchor[i]!=marker(31,i))return 24;
        dsh_heap_free(anchor);
        anchor=dsh_heap_alloc(R-1U);
        if(anchor!=dsh_heap_reserve_v276+1U)return 25;
        /* Short free terminal extent must remain intact on refused growth.''').replace('        return 0;\n}', '        return 0;\n}',1);s=s.replace('        if(current!=floor_word)return 22;\n        return 0;','        if(current!=floor_word)return 22;\n        dsh_heap_free(anchor);\n        anchor=dsh_heap_alloc(R-1U);\n        if(anchor!=dsh_heap_reserve_v276+1U)return 26;\n        dsh_heap_free(anchor);\n        return 0;');s=s.replace('heap_peak_words_v243','heap_peak_words_v276').replace('heap_refusals_v243','heap_refusals_v276');q.write_text(s)
