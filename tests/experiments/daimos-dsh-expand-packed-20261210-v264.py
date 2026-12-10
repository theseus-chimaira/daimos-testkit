#!/usr/bin/env python3
"""Reuse existing packed slice and decimal formatter in expansion."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('range','uint','scan','all')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh';p=d/'dsh_env.c';s=p.read_text()
if v in ('range','all'):
    old='''        unsigned int i;

        dsh_s6_clear(&name);
        for (i = first; i < last; ++i)
                if (dsh_s6_append(&name, dsh_record_get(in, i)) != 0)
                        return 0;'''
    assert s.count(old)==1;s=s.replace(old,'''        if(dsh_copy_range_v200(&name,in+1U,first,last)) return 0;''')
if v in ('uint','all'):
    a=s.index('        char digits[12];');b=s.index('\n}',a)
    s=s[:a]+'''#ifdef DSH_NATIVE_OUTPUT_V200
        kword_t digits[3];
        u_uint_s6(digits,(kword_t)value);
        return dsh_s6_append_record(out,digits);
#else
'''+s[a:b]+'\n#endif'+s[b:]
    q=dst/'userland/Makefile';t=q.read_text();old='$(USERLAND_BUILD)/dsh/dsh/dsh_s6.dobj: DSH_NATIVE_FLAGS = -DDSH_NATIVE_S6 -DDSH_NATIVE_OUTPUT_V200';assert t.count(old)==1;q.write_text(t.replace(old,old+'\n$(USERLAND_BUILD)/dsh/dsh/dsh_env.dobj: DSH_NATIVE_FLAGS = -DDSH_NATIVE_OUTPUT_V200'))
if v in ('scan','all'):
    a=s.rindex("                if (ch == '[') {");b=s.index('                /* PWD is virtual',a)
    s=s[:a]+'''                {
                        int bracket=ch=='[';
                        if(bracket) ++i;
                        first=i;
                        while(i<len && dsh_name_char(dsh_record_get(in,i),i==first)) ++i;
                        last=i;
                        if(bracket) {
                                if(i==first || i>=len) return -1;
                                ch=dsh_record_get(in,i);
#if !DSH_MINIMAL_PROFILE
                                if(ch==':') {
                                        if(prompt || dsh_param_expand(st,in,out,
                                            out_quote_mask,masks,first,last,&i,len,depth)) return -1;
                                        goto mark_quotes;
                                }
#endif
                                if(ch!=']') return -1;
                                ++i;
                        }
                }
'''+s[b:]
p.write_text(s)
