#!/usr/bin/env python3
"""Specialize the private V64 executor; retain the C encoder for host tests.
No production source files are modified.
"""
from pathlib import Path
import sys
src,out=map(Path,sys.argv[1:3])
records='--records' in sys.argv[3:]
s=src.read_text()
a=s.index('static int\ndsh_append_env_record(')
b=s.index('static int\ndsh_build_run(',a)
s=s[:a]+'''#if defined(__PDP10__) && !defined(__COMPILER_KCC__)
extern int dsh_append_env_record_v65(kword_t *,unsigned int,
    unsigned int *,const struct dsh_var *);
#define dsh_append_env_record dsh_append_env_record_v65
#else
'''+s[a:b]+'#endif\n\n'+s[b:]
if records:
    a=s.index('static int\ndsh_append_record(')
    b=s.index('/* Append NAME=VALUE',a)
    s=s[:a]+"""#if defined(__PDP10__) && !defined(__COMPILER_KCC__)
extern int dsh_append_record_v65(kword_t *,unsigned int,
    unsigned int *,const kword_t *);
extern int dsh_append_path_v65(kword_t *,unsigned int,
    unsigned int *,const struct dsh_s6 *);
#define dsh_append_record dsh_append_record_v65
#define dsh_append_path dsh_append_path_v65
#else
"""+s[a:b]+"#endif\n\n"+s[b:]
with out.open('x') as f:f.write(s)
