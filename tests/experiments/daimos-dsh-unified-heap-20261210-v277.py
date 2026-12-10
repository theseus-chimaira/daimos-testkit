#!/usr/bin/env python3
"""One address-ordered free list for the disjoint reserve and BRK ranges."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);n=int(sys.argv[3]);assert 32<=n<=732
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_heap.c';s=p.read_text();a=s.index('/* Use otherwise');b=s.index('        at = dsys_brk(0UL);',a)
s=s[:a]+'''/* The reserve is below the BRK floor, separated by the stack.
 * One address-ordered list therefore searches the reserve first.
 * Only physically adjacent extents are coalesced or grown. */
#define DSH_RESERVE_V276_WORDS %dU
static kword_t dsh_heap_reserve_v276[DSH_RESERVE_V276_WORDS];

kword_t *
dsh_heap_alloc(unsigned int words)
{
        struct dsh_heap_block **link;
        struct dsh_heap_block *block;
        int need,remain;
        kword_t at;
        if(words==0U || words>0777777U-2U) return 0;
        need=words+1U;
        if(!dsh_heap_reserve_v276[0]) {
                block=(struct dsh_heap_block *)dsh_heap_reserve_v276;
                block->words=DSH_RESERVE_V276_WORDS;
                block->next=0;
                dsh_heap_free_list=block;
        }
        link=&dsh_heap_free_list;
        while((block=*link)!=0) {
                if(block->words>=need) {
                        remain=block->words-need;
                        if(remain>1) {
                                block->words=remain;
                                block=(struct dsh_heap_block *)((kword_t *)block+remain);
                                block->words=need;
                        } else *link=block->next;
                        return (kword_t *)block+1U;
                }
                link=&block->next;
        }
'''%n+s[b:];s=s.replace('dsh_heap_list_v276(block)','&dsh_heap_free_list');p.write_text(s)
