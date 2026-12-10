#!/usr/bin/env python3
"""Compare compact coalescing, BRK extension and allocation tails."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3];assert v in ('merge','grow','alloc','all')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_heap.c';s=p.read_text()
if v in ('merge','all'):
 a=s.index('        block->next = cur;',s.index('void\ndsh_heap_free('));b=s.index('        /* Unlink only',a)
 s=s[:a]+'''        if (prev != 0 && (kword_t *)prev + prev->words == (kword_t *)block) {
                prev->words += block->words;
                block = prev;
                link = prev_link;
        }
        if (cur != 0 && (kword_t *)block + block->words == (kword_t *)cur) {
                block->words += cur->words;
                cur=cur->next;
        }
        block->next=cur;
        *link=block;
'''+s[b:]
if v in ('grow','all'):
 s=s.replace('int need, span, remain, extra;', 'int need, span, remain;')
 old='''                at = dsys_brk(0UL);
                extra = need - span;
                if (at != (kword_t)(unsigned long)((kword_t *)block + span) ||
                    extra > 0777777 - (int)at)
                        return 0;
                if (dsys_brk(at + extra) != at + extra)
                        return 0;''';assert s.count(old)==1
 s=s.replace(old,'''                at=(kword_t)(unsigned long)block;
                if (at+span != dsys_brk(0UL) || need > 0777777 - (int)at)
                        return 0;
                if (dsys_brk(at+need) != at+need) return 0;''')
if v in ('alloc','all'):
 old='''                                block->words=need;
                        } else *link=block->next;
                        return (kword_t *)block+1U;''';assert s.count(old)==1
 s=s.replace(old,'''                                goto publish;
                        }
                        *link=block->next;
                        return (kword_t *)block+1U;''').replace('        block->words = need;\n        return (kword_t *)block + 1U;', 'publish:\n        block->words = need;\n        return (kword_t *)block + 1U;',1)
if len(sys.argv)>4:
 n=int(sys.argv[4]);assert 32<=n<=731
 s=s.replace('#define DSH_RESERVE_V276_WORDS 720U',f'#define DSH_RESERVE_V276_WORDS {n}U')
p.write_text(s)
