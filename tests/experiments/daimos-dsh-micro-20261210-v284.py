#!/usr/bin/env python3
"""Compare small keyword, range, startup and alias scan changes."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3].split(',');shutil.copytree(src,dst,symlinks=True);d=dst/'userland/dsh'
if 'keyword' in v:
 p=d/'dsh_s6.c';s=p.read_text();s=s.replace('static unsigned int\ndsh_keyword(int type, unsigned int len, kword_t first)','unsigned int\ndsh_record_kw(const kword_t *t)',1);s=s.replace('        kword_t key;\n        unsigned int i;','        unsigned int len=DSH_RECORD_LEN(t),i;\n        kword_t key,first;',1);a=s.index('        if (type != DSH_T_WORD');b=s.index('        key = first | len;',a);s=s[:a]+'''        if (len<2U || len>5U || ((t[0]>>DSH_RECORD_TYPE_SHIFT)&037UL)!=DSH_T_WORD) return 0U;
        first=t[1];
        if(first&077UL) return 0U;
'''+s[b:];a=s.index('\nunsigned int\ndsh_record_kw(',s.index('return i + 1U;'));b=s.index('\n#ifndef DSH_NATIVE_S6',a);s=s[:a]+'\n'+s[b:];p.write_text(s)
if 'range' in v:
 p=d/'dsh_s6.c';s=p.read_text();old='if (first>last || last-first>DSH_S6_MAX_CHARS)';assert s.count(old)==1;s=s.replace(old,'if (first>last || (unsigned int)(last-first)>DSH_S6_MAX_CHARS)');# second form uses subtraction only on admitted character offsets; keep generic contract
 p.write_text(s)
if 'class' in v:
 p=d/'dsh_s6.c';s=p.read_text();s=s.replace('if(ch<32 || ch>95) return 0;\n        return dsh_record_get(classes,(unsigned int)(ch-32))-32;','if((unsigned int)ch-32U>63U) return 0;\n        return dsh_record_get(classes,(unsigned int)ch-32U)-32;');p.write_text(s)
if 'startup' in v:
 p=d/'dsh_init.c';s=p.read_text();old='''        unsigned int i;

        if (count > DSH_MAX_ARGS)
                return -1;
        for (i = 0U; i < count; ++i)
                if (argv[first + i] == 0 ||
                    (argv[first + i][0] & 0777777UL) > DSH_S6_MAX_CHARS)''';assert s.count(old)==1;s=s.replace(old,'''        if (count > DSH_MAX_ARGS)
                return -1;
        argv+=first;
        while(count--) {
                const kword_t *arg=*argv++;
                if (arg == 0 || (arg[0] & 0777777UL) > DSH_S6_MAX_CHARS)''').replace('                        return -1;\n        return 0;\n}\n\n/* The mode','                        return -1;\n        }\n        return 0;\n}\n\n/* The mode',1);p.write_text(s)
if 'alias' in v:
 p=d/'dsh_exec.c';s=p.read_text();old="""                while (p < (unsigned int)value[0] && dsh_record_get(value, p) != ' ')
                        ++p;""";assert s.count(old)==1;s=s.replace(old,'''                {
                        int next=u_s6_find(value+1U,(unsigned int)value[0],p,0U);
                        p=next<0?(unsigned int)value[0]:(unsigned int)next;
                }''');p.write_text(s)
if len(sys.argv)>4:
 n=int(sys.argv[4]);assert 32<=n<=820;p=d/'dsh_heap.c';s=p.read_text();assert s.count('#define DSH_RESERVE_V276_WORDS 740U')==1;p.write_text(s.replace('#define DSH_RESERVE_V276_WORDS 740U',f'#define DSH_RESERVE_V276_WORDS {n}U'))
