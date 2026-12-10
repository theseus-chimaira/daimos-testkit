#!/usr/bin/env python3
"""Borrow the admitted fixed native prefix through synchronous OPEN/STAT."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('borrow','both')
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
a=s.index('static int\ndsh_glob_walk(');b=s.index('static int\ndsh_glob_argv(',a);t=s[a:b]
old='''                if(saw_wild && (dsh_s6_pack(prefix,scratch->record,U_PATH_WORDS) ||
                    dsys_stat(scratch->record,&scratch->io.stbuf))) return 0;''';assert t.count(old)==1
t=t.replace(old,'''#ifdef DSH_NATIVE_RUN_V202
                if(saw_wild && dsys_stat((kword_t *)prefix,&scratch->io.stbuf)) return 0;
#else
'''+old+'\n#endif')
old='''        } else if(dsh_s6_pack(prefix,scratch->record,U_PATH_WORDS)) return 0;
        fd=dsh_fd_open(scratch->record,SYS_O_RDONLY);''';assert t.count(old)==1
t=t.replace(old,'''        }
#ifdef DSH_NATIVE_RUN_V202
        /* The prefix is canonical, at most 64 chars and remains live
         * until OPEN returns. The directory-entry scratch is independent. */
        fd=dsh_fd_open(prefix->len?(kword_t *)prefix:scratch->record,SYS_O_RDONLY);
#else
        else if(dsh_s6_pack(prefix,scratch->record,U_PATH_WORDS)) return 0;
        fd=dsh_fd_open(scratch->record,SYS_O_RDONLY);
#endif''')
s=s[:a]+t+s[b:]
if v=='both':
    old="if(s->len && !(s->len==1U && dsh_s6_get(s,0U)=='/'))";assert s.count(old)==1;s=s.replace(old,"if(s->len && !(s->len==1U && (s->words[0]>>30U)==017U))")
p.write_text(s)
