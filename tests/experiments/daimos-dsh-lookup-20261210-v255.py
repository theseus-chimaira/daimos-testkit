#!/usr/bin/env python3
"""Compare counted constant comparisons and one assignment admission."""
from pathlib import Path
import shutil,sys,re
src,dst=map(Path,sys.argv[1:3]); v=sys.argv[3]
assert v in ('packed','assignment','both','path')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
def words(s):
 return [len(s)]+[sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(s[i:i+6])) for i in range(0,len(s),6)]
if v in ('packed','both'):
 for f in ('dsh_exec.c','dsh_init.c'):
  p=d/f;s=p.read_text();names=sorted(set(re.findall(r'dsh_s6_eq_text\([^,]+,\s*"([A-Z0-9-]+)"\)',s)))
  decl='';
  for i,name in enumerate(names):
   ident='dsh_const_v255_'+str(i)
   decl+='static const kword_t '+ident+'[]={'+','.join('0%oUL'%n for n in words(name))+'};\n'
   s=re.sub(r'dsh_s6_eq_text\(([^,]+),\s*"'+re.escape(name)+r'"\)',lambda m:'dsh_s6_equal_record('+m[1]+','+ident+')',s)
  assert 'dsh_s6_eq_text(' not in s
  # Insert after includes, before any function that uses the constants.
  a=s.index('\n',s.index('#include "dsh.h"' if f=='dsh_exec.c' else '#include "dsh_init.h"'))+1
  s=s[:a]+'\n/* Plain counted SIXBIT literals; equality ignores unused tail bits. */\n'+decl+s[a:];p.write_text(s)
if v in ('assignment','both'):
 p=d/'dsh_exec.c';s=p.read_text();a=s.index('static int\ndsh_exec_simple_expanded(');b=s.index('/* Only builtins materialize',a);t=s[a:b];t=t.replace('        int eq;','        int eq=0;',1)
 old='''if (builtin != DSH_BI_NONE || fn || (!command && argc==1U && dsh_find_equal_v232(name.words,name.len)>0))''';assert t.count(old)==1;t=t.replace(old,'if (builtin != DSH_BI_NONE || fn || eq>0)');p.write_text(s[:a]+t+s[b:])
if v=='path':
 p=d/'dsh_init.h';s=p.read_text();assert s.count('        struct dsh_s6 path;\n')==1;p.write_text(s.replace('        struct dsh_s6 path;\n',''))
 p=d/'dsh_init.c';s=p.read_text();s=s.replace('        plan->mode = DSH_START_LOOP;','        struct dsh_s6 path;\n        plan->mode = DSH_START_LOOP;',1).replace('&plan->path','&path');s=s.replace('(void)dsh_s6_copy(&st->identity, &path);','(void)dsh_s6_from_counted(&st->identity, argv[1]);');p.write_text(s)
 p=d/'dsh.c';s=p.read_text();assert s.count('&plan.path')==1;p.write_text(s.replace('&plan.path','&dsh_main_state.identity'))
