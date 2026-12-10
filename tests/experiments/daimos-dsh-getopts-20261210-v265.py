#!/usr/bin/env python3
"""Compare GETOPTS publication using existing counted primitives."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('decimal','option','both','read')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
if v in ('decimal','both'):
    old='''        dsh_s6_clear(&value);
        if (index >= 10U)
                (void)dsh_s6_append(&value, '0' + (int)(index / 10U));
        (void)dsh_s6_append(&value, '0' + (int)(index % 10U));
        if (dsh_var_set(st, (const struct dsh_s6 *)special, &value, -1) != 0)'''
    assert s.count(old)==1
    s=s.replace(old,'''#ifdef DSH_NATIVE_RUN_V202
        {
                kword_t digits[3];
                u_uint_s6(digits,(kword_t)index);
                if(dsh_var_set_counted_v213(st,special,digits,-1)!=0) return 2;
        }
#else
'''+old+'''\n                return 2;
#endif''',1).replace('#endif\n                return 2;\n        dsh_opt_offset','#endif\n        dsh_opt_offset',1)
if v in ('option','both'):
    old='''                if (r.silent)
                        (void)dsh_s6_append(&value, r.option);
                else {
                        (void)dsh_s6_append(&value,r.option);'''
    assert s.count(old)==1;s=s.replace(old,'''                (void)dsh_s6_append(&value,r.option);
                if (!r.silent) {''')
if v=='read':
    old="                else while(pos<end && dsh_s6_get(&line,pos)!=' ') ++pos;"
    assert s.count(old)==1;s=s.replace(old,"                else {\n                        int next=u_s6_find(line.words,end,pos,0U);\n                        pos=next<0?end:(unsigned int)next;\n                }")
p.write_text(s)
