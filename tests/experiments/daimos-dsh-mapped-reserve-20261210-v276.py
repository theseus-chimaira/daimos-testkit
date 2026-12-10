#!/usr/bin/env python3
"""Private comparison: put a bounded heap extent in already mapped BSS."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);n=int(sys.argv[3]);assert 32<=n<=732
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_heap.c';s=p.read_text();a=s.index('kword_t *\ndsh_heap_alloc(');b=s.index('        at = dsys_brk(0UL);',a)
s=s[:a]+'''/* Use otherwise unmapped-to-objects words before the aligned stack.
 * Separate lists keep BRK ownership and the existing dynamic observer
 * independent of the reserve. The first header is always nonzero
 * after initialization, even when the reserve is completely occupied. */
#define DSH_RESERVE_V276_WORDS %dU
static kword_t dsh_heap_reserve_v276[DSH_RESERVE_V276_WORDS];
static struct dsh_heap_block *dsh_heap_reserve_head_v276;

static struct dsh_heap_block **
dsh_heap_list_v276(const struct dsh_heap_block *block)
{
        unsigned long at=(unsigned long)block;
        return at>=(unsigned long)dsh_heap_reserve_v276 &&
            at<(unsigned long)(dsh_heap_reserve_v276+DSH_RESERVE_V276_WORDS) ?
            &dsh_heap_reserve_head_v276 : &dsh_heap_free_list;
}

static inline kword_t *
dsh_heap_take_v276(struct dsh_heap_block **link,int need)
{
        struct dsh_heap_block *block;
        int remain;
        while ((block = *link) != 0) {
                if (block->words >= need) {
                        remain = block->words - need;
                        if (remain > 1) {
                                block->words = remain;
                                block = (struct dsh_heap_block *)
                                    ((kword_t *)block + remain);
                                block->words = need;
                        } else *link = block->next;
                        return (kword_t *)block + 1U;
                }
                link = &block->next;
        }
        return 0;
}

kword_t *
dsh_heap_alloc(unsigned int words)
{
        struct dsh_heap_block *block;
        kword_t *p;
        int need;
        kword_t at;
        if (words == 0U || words > 0777777U - 2U) return 0;
        need=words+1U;
        if (!dsh_heap_reserve_v276[0]) {
                block=(struct dsh_heap_block *)dsh_heap_reserve_v276;
                block->words=DSH_RESERVE_V276_WORDS;
                block->next=0;
                dsh_heap_reserve_head_v276=block;
        }
        p=dsh_heap_take_v276(&dsh_heap_reserve_head_v276,need);
        if(p) return p;
        p=dsh_heap_take_v276(&dsh_heap_free_list,need);
        if(p) return p;
'''%n+s[b:]
s=s.replace('        link = &dsh_heap_free_list;\n        end =','        link = dsh_heap_list_v276(block);\n        end =',1)
s=s.replace('        prev_link = link = &dsh_heap_free_list;','        prev_link = link = dsh_heap_list_v276(block);',1)
p.write_text(s)
