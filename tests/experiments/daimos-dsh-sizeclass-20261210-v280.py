#!/usr/bin/env python3
"""Private headerless size class within the existing mapped reserve."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);n=int(sys.argv[3]);reserve=int(sys.argv[4]);assert 1<=n<=32 and n*22+2<=reserve<=720
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_heap.c';s=p.read_text();s=s.replace('#define DSH_RESERVE_V276_WORDS 720U',f'#define DSH_RESERVE_V276_WORDS {reserve}U');mark='static kword_t dsh_heap_reserve_v276[DSH_RESERVE_V276_WORDS];';assert s.count(mark)==1
s=s.replace(mark,mark+'''
/* Exact 22-word allocations use a bitmap instead of individual headers.
 * Other sizes retain the ordinary allocator. No logical allocation limit
 * is introduced: exhausted size class falls back to the shared heap. */
#define DSH_CLASS_V280_WORDS 22U
#define DSH_CLASS_V280_SLOTS %dU
#define DSH_CLASS_V280_END (DSH_CLASS_V280_WORDS*DSH_CLASS_V280_SLOTS)
static kword_t dsh_class_busy_v280;

static int
dsh_class_contains_v280(const kword_t *p)
{
        return (unsigned long)p >= (unsigned long)dsh_heap_reserve_v276 &&
            (unsigned long)p < (unsigned long)(dsh_heap_reserve_v276+DSH_CLASS_V280_END);
}
'''%n)
old='''        need=words+1U;
        if(!dsh_heap_reserve_v276[0]) {
                block=(struct dsh_heap_block *)dsh_heap_reserve_v276;
                block->words=DSH_RESERVE_V276_WORDS;''';assert s.count(old)==1
s=s.replace(old,'''        if(words==DSH_CLASS_V280_WORDS) {
                unsigned int i;
                kword_t bit=1UL;
                for(i=0U;i<DSH_CLASS_V280_SLOTS;++i,bit<<=1U) {
                        if(!(dsh_class_busy_v280&bit)) {
                                dsh_class_busy_v280|=bit;
                                return dsh_heap_reserve_v276+i*DSH_CLASS_V280_WORDS;
                        }
                }
        }
        need=words+1U;
        if(!dsh_heap_reserve_v276[DSH_CLASS_V280_END]) {
                block=(struct dsh_heap_block *)(dsh_heap_reserve_v276+DSH_CLASS_V280_END);
                block->words=DSH_RESERVE_V276_WORDS-DSH_CLASS_V280_END;''')
a=s.index('int\ndsh_heap_grow(');b=s.index('        block = (struct dsh_heap_block *)(payload - 1U);',a);s=s[:b]+'''        if(dsh_class_contains_v280(payload)) return words<=DSH_CLASS_V280_WORDS;
'''+s[b:];a=s.index('void\ndsh_heap_trim(');b=s.index('        block = (struct dsh_heap_block *)(payload - 1U);',a);s=s[:b]+'''        if(dsh_class_contains_v280(payload)) return;
'''+s[b:];a=s.index('void\ndsh_heap_free(');b=s.index('        block = (struct dsh_heap_block *)(payload - 1U);',a);s=s[:b]+'''        if(dsh_class_contains_v280(payload)) {
                unsigned int i=(unsigned int)(payload-dsh_heap_reserve_v276)/DSH_CLASS_V280_WORDS;
                dsh_class_busy_v280&=~(1UL<<i);
                return;
        }
'''+s[b:];p.write_text(s)
