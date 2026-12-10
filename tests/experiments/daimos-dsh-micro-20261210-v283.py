#!/usr/bin/env python3
"""Compare small code reductions without changing resource or wire contracts."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3];assert v in ('keyword','clear','dash','read','all','selected')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
if v in ('keyword','all','selected'):
 p=d/'dsh_s6.c';s=p.read_text();old='type != DSH_T_WORD || len < 2U || len > 5U ||';assert s.count(old)==1;s=s.replace(old,'type != DSH_T_WORD ||');p.write_text(s)
if v in ('clear','all'):
 p=d/'dsh_s6.c';s=p.read_text();old='        line->len = 0U;\n        dsh_clear_words(line->words, DSH_LINE_MAX_WORDS);';assert s.count(old)==1;s=s.replace(old,'#ifdef DSH_NATIVE_S6\n        __builtin_memset(line,0,sizeof(*line));\n#else\n'+old+'\n#endif');p.write_text(s)
if v in ('dash','all','selected'):
 p=d/'dsh_exec.c';s=p.read_text();assert s.count("name->len != 0U && dsh_s6_get(name, 0U) == '-'")==1;s=s.replace("name->len != 0U && dsh_s6_get(name, 0U) == '-'","name->len != 0U && (name->words[0]>>30U)==015U");assert s.count("name.len != 0U && dsh_s6_get(&name, 0U) == '-'")==1;s=s.replace("name.len != 0U && dsh_s6_get(&name, 0U) == '-'","name.len != 0U && (name.words[0]>>30U)==015U");p.write_text(s)
if v in ('read','all'):
 p=d/'dsh_exec.c';s=p.read_text();old="while (pos < end && dsh_s6_get(&line,pos) == ' ') ++pos;";assert s.count(old)==1;s=s.replace(old,"while (pos < end && dsh_s6_get(&line,pos) == ' ') ++pos;") # retain leading space scan; compare common assignment path
 old='''        if (argc == 2U) {
                if (dsh_assign_var(st,(const struct dsh_s6 *)argv[1],&line,0) != 0) return 1;
                return status;
        }''';assert s.count(old)==1;s=s.replace(old,'''        if (argc == 2U)
                return dsh_assign_var(st,(const struct dsh_s6 *)argv[1],&line,0) ? 1 : status;''');p.write_text(s)
if len(sys.argv)>4:
 n=int(sys.argv[4]);assert 32<=n<=800;p=d/'dsh_heap.c';s=p.read_text();assert s.count('#define DSH_RESERVE_V276_WORDS 730U')==1;p.write_text(s.replace('#define DSH_RESERVE_V276_WORDS 730U',f'#define DSH_RESERVE_V276_WORDS {n}U'))
