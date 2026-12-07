#!/usr/bin/env python3
"""Use already validated substring extents throughout the private shell."""
from pathlib import Path
import sys
repo,src,out=map(Path,sys.argv[1:])
s=src.read_text()
a=s.index('/* All range callers supply indices')
b=s.index('static int\ndsh_find_equal(',a)
s=s[:a]+'''/* Callers derive both endpoints from the same validated string:
 * assignment separator search or PATH component traversal. */
static void
dsh_copy_range(struct dsh_s6 *dst,const struct dsh_s6 *src,
    unsigned int first,unsigned int last)
{
        dsh_s6_clear(dst);
        dst->len=last-first;
        u_s6_slice(dst->words,src->words,first,dst->len);
}

'''+s[b:]
a=s.index('static int\ndsh_split_assignment(')
b=s.index('static int\ndsh_parse_octal(',a)
s=s[:a]+'''static void
dsh_split_assignment(const struct dsh_s6 *word,unsigned int eq,
    struct dsh_s6 *name,struct dsh_s6 *value)
{
        dsh_copy_range(name,word,0U,eq);
        dsh_copy_range(value,word,eq+1U,word->len);
}

'''+s[b:]
s=s.replace('''if ((builtin == DSH_BI_SET && eq == 0) ||
                            dsh_split_assignment(&argv[0],(unsigned int)eq,
                            &name,&value)!=0)
                                return 2;''','''if (builtin == DSH_BI_SET && eq == 0)
                                return 2;
                        dsh_split_assignment(&argv[0],(unsigned int)eq,&name,&value);''')
s=s.replace('''if (dsh_split_assignment(&argv[0], (unsigned int)eq,
                    &name, &value) != 0)
                        return 2;''','''dsh_split_assignment(&argv[0],(unsigned int)eq,&name,&value);''')
s=s.replace('''if (dsh_split_assignment(word, eq, &name, &value) != 0)
                return DSH_ERROR;''','''dsh_split_assignment(word,eq,&name,&value);''')
s=s.replace('''if (dsh_copy_range(out, dirs, first, last) != 0)
                return -1;''','''dsh_copy_range(out,dirs,first,last);''')
assert s.count('dsh_copy_range(')==4 and s.count('dsh_split_assignment(')==4
(out/'executor-v72.c').write_text(s)
s=(repo/'userland/dsh/dsh_env.c').read_text().replace('#include "dsh.h"','#include "dsh.h"\n#include "u.h"')
a=s.index('        struct dsh_s6 name;',s.index('dsh_var_get_range('))
b=s.index('        return dsh_var_get(st, &name);',a)
s=s[:a]+'''        struct dsh_s6 name;

        /* Name endpoints are established by the validated token scan. */
        dsh_s6_clear(&name);
        name.len=last-first;
        u_s6_slice(name.words,in+1U,first,name.len);
'''+s[b:]
(out/'env-v72.c').write_text(s)
