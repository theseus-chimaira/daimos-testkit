#!/usr/bin/env python3
"""Compare shared glob scratch and reuse of the expansion word."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3]
assert v in ('scratch','pattern','both','range')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh';p=d/'dsh_exec.c';s=p.read_text()
if v in ('scratch','both','range'):
    a=s.index('/* No scratch member is live across a recursive descent. */');b=s.index('static int\ndsh_glob_walk',a)
    t=s[a:b];s=s[:a]+s[b:]
    h=d/'dsh.h';u=h.read_text();a=u.index('union dsh_transient_v43 {');u=u[:a]+t+u[a:];u=u.replace('        kword_t run[DSH_RUN_LOCAL_WORDS];','        kword_t run[DSH_RUN_LOCAL_WORDS];\n        struct dsh_glob_scratch_v233 glob;');h.write_text(u)
    s=s.replace('        struct dsh_glob_scratch_v233 scratch;\n','').replace('v, &pos,&scratch)', 'v, &pos,&dsh_transient_v43.glob)')
if v in ('pattern','both'):
    a=s.index('static int\ndsh_glob_argv(');b=s.index('/* -1 means unchanged',a);t=s[a:b];t=t.replace('const struct dsh_mask *quote_masks)','const struct dsh_mask *quote_masks, struct dsh_s6 *pattern)').replace('struct dsh_s6 pattern, prefix;','struct dsh_s6 prefix;').replace('&pattern','pattern').replace('pattern.len','pattern->len');s=s[:a]+t+s[b:];s=s.replace('return dsh_glob_argv(v, quote_masks);','return dsh_glob_argv(v, quote_masks, &word);')
if v=='range':
    # The complete native path is at most 66 chars; ordinary glob path
    # operands are at most 64. Use only its counted prefix capacity.
    h=d/'dsh.h';u=h.read_text();u=u.replace('kword_t record[U_PATH_WORDS];','kword_t record[DSH_S6_MAX_WORDS+1U];');h.write_text(u)
    a=s.index('static int\ndsh_glob_walk(');b=s.index('static int\ndsh_glob_argv(',a);s=s[:a]+s[a:b].replace('U_PATH_WORDS','DSH_S6_MAX_WORDS+1U')+s[b:]
p.write_text(s)
