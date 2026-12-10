#!/usr/bin/env python3
"""Compare shared assignment publication and aligned startup slice."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('assign','line','both')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
if v in ('assign','both'):
    p=d/'dsh_exec.c';s=p.read_text();a=s.index('static int\ndsh_exec_assignment(');b=s.index('\n}',a)+2;t=s[a:b];s=s[:a]+s[b:];t=t.replace('dsh_exec_assignment(', 'dsh_exec_assignment_v272(').replace('unsigned int eq)', 'unsigned int eq,int exported)').replace('&name, &value, 0)', '&name, &value, exported)');a=s.index('/* Fixed strings are materialized');s=s[:a]+t+'\n\n'+s[a:];s=s.replace('dsh_exec_assignment(st, &name,\n                            (unsigned int)eq)', 'dsh_exec_assignment_v272(st, &name,\n                            (unsigned int)eq,0)');old='''        if(eq<0 || (eq==0 && builtin==DSH_BI_ALIAS) ||
            dsh_split_assignment_v232(word->words,word->len,(unsigned int)eq,
                &name,&value)) return DSH_ERROR;
        if(builtin==DSH_BI_EXPORT) return dsh_assign_var(st,&name,&value,1)!=0;''';assert s.count(old)==1;s=s.replace(old,'''        if(builtin==DSH_BI_EXPORT)
                return dsh_exec_assignment_v272(st,word,(unsigned int)eq,1);
        if(eq<=0 || dsh_split_assignment_v232(word->words,word->len,
            (unsigned int)eq,&name,&value)) return DSH_ERROR;''');p.write_text(s)
if v in ('line','both'):
    p=d/'dsh_init.c';s=p.read_text();a=s.index('static int\ndsh_line_from_counted(');b=s.index('\n}',a)+2;t=s[a:b];t=t.replace('        unsigned int words;\n        unsigned int i;\n','');a1=t.index('        words =');b1=t.index('        return 0;',a1);t=t[:a1]+'''        /* Existing slice copies aligned words and canonicalizes padding. */
        u_s6_slice(line->words,record+1U,0U,chars);
'''+t[b1:];s=s[:a]+t+s[b:];p.write_text(s)
