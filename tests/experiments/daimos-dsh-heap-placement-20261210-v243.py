#!/usr/bin/env python3
"""Compare heap placement with identical live-block and public ABI."""
from pathlib import Path
import shutil, sys
src, dst = map(Path, sys.argv[1:3])
v = sys.argv[3]
assert v in ('upper', 'best', 'bestupper', 'tail')
shutil.copytree(src, dst, symlinks=True)
p = dst / 'userland/dsh/dsh_heap.c'
s = p.read_text()
a=s.index('        link = &dsh_heap_free_list;')
b=s.index('        at = dsys_brk(0UL);',a)
old=s[a:b]
if v in ('best','bestupper'):
    s=s[:a]+'''        /* Prefer an exact fit, otherwise the smallest adequate extent.
         * Equal sizes retain ascending-address order. */
        link = &dsh_heap_free_list;
        {
                struct dsh_heap_block **best = 0;
                while ((block = *link) != 0) {
                        if (block->words >= need &&
                            (!best || block->words < (*best)->words)) {
                                best = link;
                                if (block->words == need) break;
                        }
                        link = &block->next;
                }
                if (best) {
                        link = best;
                        block = *link;
'''+old[old.index('                        remain ='):old.index('                }\n                link = &block->next;')]+'''                }
        }
'''+s[b:]
if v in ('upper','bestupper'):
    old='''                                tail = (struct dsh_heap_block *)
                                    ((kword_t *)block + need);
                                tail->words = remain;
                                tail->next = block->next;
                                *link = tail;
                                block->words = need;'''
    new='''                                /* Preserve the free prefix and its link. */
                                block->words = remain;
                                block = (struct dsh_heap_block *)
                                    ((kword_t *)block + remain);
                                block->words = need;'''
    assert s.count(old)==1
    s=s.replace(old,new,1)
    s=s.replace('        struct dsh_heap_block *tail;\n','',1)
if v=='tail':
    s=s.replace('        int remain;\n        kword_t at;', '        int remain;\n        struct dsh_heap_block **last = 0;\n        kword_t at;',1)
    s=s.replace('                link = &block->next;\n        }\n        at = dsys_brk(0UL);', '''                last = link;
                link = &block->next;
        }
        at = dsys_brk(0UL);''',1)
    old='''        if (at == (kword_t)-1L || need > 0777777 - (int)at)
                return 0;
        if (dsys_brk(at + need) != at + need)
                return 0;
        block = (struct dsh_heap_block *)(unsigned long)at;
        block->words = need;'''
    new='''        if (at == (kword_t)-1L) return 0;
        /* A refused earlier shrink can leave a short terminal span.
         * Extend only the missing words; publish after successful BRK. */
        remain = need;
        block = (struct dsh_heap_block *)(unsigned long)at;
        if (last && (kword_t)(unsigned long)((kword_t *)*last +
            (*last)->words) == at) {
                block = *last;
                remain -= block->words;
        } else last = 0;
        if (remain > 0777777 - (int)at ||
            dsys_brk(at + remain) != at + remain) return 0;
        if (last) *last = 0;
        block->words = need;'''
    assert s.count(old)==1
    s=s.replace(old,new,1)
p.write_text(s)
