#!/usr/bin/env python3
"""Borrow validated plain argv records at the existing native ABI boundary."""
from pathlib import Path
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('names','split','compact')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
p=d/'dsh_exec.c'
s=p.read_text()
a=s.index('static int\ndsh_name_valid_v208(')
b=s.index('static int\ndsh_exec_function(',a)
t=s[a:b]
t=t.replace('const struct dsh_s6 *name)','const kword_t *name)',1)
t=t.replace('if (!name->len) return 0;', 'if (!name || !name[0] || name[0]>DSH_S6_MAX_CHARS) return 0;',1)
t=t.replace('i<name->len','i<name[0]',1).replace('dsh_s6_get(name,i)','dsh_record_get(name,i)',1)
# The native slot/shadow API reads only the length and used words.
# Existing counted argv admission guarantees plain bounded lengths.
t=t.replace('struct dsh_s6 name,value;','const struct dsh_s6 *name,*value;\n        static const kword_t empty[]={0};')
t=t.replace('dsh_s6_from_counted(&name,argv[1]) || !dsh_name_valid_v208(&name)','!dsh_name_valid_v208(argv[1])')
t=t.replace('''        dsh_s6_clear(&value);
        if (argc==3U && dsh_s6_from_counted(&value,argv[2]))
                return DSH_ERROR;''','''        name=(const struct dsh_s6 *)argv[1];
        if(argc==3U && argv[2][0]>DSH_S6_MAX_CHARS) return DSH_ERROR;
        value=(const struct dsh_s6 *)(argc==3U?argv[2]:empty);''')
t=t.replace('st,&name','st,name').replace('var,&name,&value','var,name,value').replace('dsh_s6_eq_text(&name,','dsh_s6_eq_text(name,')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_getopts(')
b=s.index('/* Numeric builtins',a)
t=s[a:b]
t=t.replace('struct dsh_s6 name, value, special;','const struct dsh_s6 *name;\n        struct dsh_s6 value, special;')
t=t.replace('''        if (argc < 3U || dsh_s6_from_counted(&name, argv[2]) != 0 ||
            !dsh_name_valid_v208(&name) || dsh_s6_eq_text(&name, "OPTIND") ||
            dsh_s6_eq_text(&name, "OPTARG"))''','''        if(argc<3U || !dsh_name_valid_v208(argv[2])) return 2;
        name=(const struct dsh_s6 *)argv[2];
        if (dsh_s6_eq_text(name, "OPTIND") || dsh_s6_eq_text(name, "OPTARG"))''')
t=t.replace('dsh_var_set(st, &name,','dsh_var_set(st, name,')
if variant=='compact':
    # Both names are exactly six characters. The native variable API
    # requires only the used words, not the unused fixed string tail.
    t=t.replace('struct dsh_s6 value, special;','struct dsh_s6 value;\n        kword_t special[2];')
    t=t.replace('''        dsh_s6_clear(&special);
        special.len = 6U;''','''        special[0]=6U;''').replace('special.words[0]','special[1]')
    t=t.replace('&special','(const struct dsh_s6 *)special')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_read_builtin(')
b=s.index('/* Fixed strings are materialized',a)
t=s[a:b].replace('struct dsh_s6 name, line, value;','struct dsh_s6 line, value;')
t=t.replace('''                if (dsh_s6_from_counted(&name,argv[i]) ||
                    !dsh_name_valid_v208(&name)) return DSH_ERROR;''','''                if (!dsh_name_valid_v208(argv[i])) return DSH_ERROR;''')
t=t.replace('                (void)dsh_s6_from_counted(&name,argv[1]);\n','').replace('                (void)dsh_s6_from_counted(&name,argv[i]);\n','')
t=t.replace('st,&name,&line','st,(const struct dsh_s6 *)argv[1],&line').replace('st,&name,&value','st,(const struct dsh_s6 *)argv[i],&value')
if variant!='names':
    # The source line remains live across every assignment. Slice only
    # the current field using the shared bounded SIXBIT library.
    t=t.replace('unsigned int i, pos, end;','unsigned int i, pos, end, first;')
    t=t.replace('''                dsh_s6_clear(&value);
                while (pos < end && dsh_s6_get(&line,pos) == ' ') ++pos;
                while (pos < end) {
                        ch = dsh_s6_get(&line,pos);
                        if (i+1U < argc && ch == ' ') break;
                        (void)dsh_s6_append(&value,ch);
                        ++pos;
                }''','''                while (pos < end && dsh_s6_get(&line,pos) == ' ') ++pos;
                first=pos;
                if(i+1U==argc) pos=end;
                else while(pos<end && dsh_s6_get(&line,pos)!=' ') ++pos;
                if(dsh_copy_range_v200(&value,line.words,first,pos)) return 1;''')
s=s[:a]+t+s[b:]
# Name grammar shares V234 class table; no new native routine.
s=s.replace("if (!(ch>='A' && ch<='Z') && ch!='_' &&\n                    !(i && ch>='0' && ch<='9')) return 0;",
    'if (!(dsh_charclass_v234(ch)&(i?48:16))) return 0;',1)
p.write_text(s)
