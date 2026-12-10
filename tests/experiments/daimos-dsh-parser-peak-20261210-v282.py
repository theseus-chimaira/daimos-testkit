#!/usr/bin/env python3
"""Compare parser allocation quanta and release of unused admitted tail."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3];assert v in ('q4','q2','exact','trim','q4trim')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_postfix_parse_v197.c';s=p.read_text()
if v in ('q4','q2','exact','q4trim'):
 old='''        /* At most seven spare words, independent of input length.
         * PF62_MAX_WORDS is a multiple of eight. */
        need=(need+7)&~7;''';assert s.count(old)==1
 q={'q4':4,'q4trim':4,'q2':2,'exact':1}[v]
 s=s.replace(old,('        /* Bound allocation slack to %d words. */\n        need=(need+%d)&~%d;'%(q-1,q-1,q-1)) if q>1 else '        /* Request exactly the admitted extent. */')
if v in ('trim','q4trim'):
 old='        *used=p.used;\n        return DSH_OK;';assert s.count(old)==1;s=s.replace(old,'        dsh_heap_trim(p.body,p.words);\n'+old)
p.write_text(s)
if len(sys.argv)>4:
 n=int(sys.argv[4]);assert 32<=n<=740
 p=dst/'userland/dsh/dsh_heap.c';s=p.read_text();assert s.count('#define DSH_RESERVE_V276_WORDS 730U')==1;p.write_text(s.replace('#define DSH_RESERVE_V276_WORDS 730U',f'#define DSH_RESERVE_V276_WORDS {n}U'))
