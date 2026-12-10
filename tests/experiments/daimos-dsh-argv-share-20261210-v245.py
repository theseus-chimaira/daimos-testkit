#!/usr/bin/env python3
"""V245: share adjacent equal expanded non-glob records, not expansions."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
a=s.index('static int\ndsh_expand_node_argv(');b=s.index('\nstatic int\ndsh_exec_assignment',a);t=s[a:b]
old='''                if (dsh_argv_insert(v, v->argc, &word) != 0)
                        return -1;'''
new='''                /* Expand every operand exactly once, including effects.
                 * Share only adjacent equal, non-glob operands. Neither
                 * record can be erased by globbing, and the command word
                 * remains unique for alias replacement. Arena rebase
                 * adjusts every logical index, including shared ones. */
                if (i>1U && dsh_s6_equal_record(&word,v->index[i-1U]) &&
                    !dsh_has_wild(&word,&quote_masks[i-1U]) &&
                    !dsh_has_wild(&word,&quote_masks[i])) {
                        v->index[i]=v->index[i-1U];
                        ++v->argc;
                } else if (dsh_argv_insert(v, v->argc, &word) != 0)
                        return -1;'''
assert t.count(old)==1
p.write_text(s[:a]+t.replace(old,new)+s[b:])
