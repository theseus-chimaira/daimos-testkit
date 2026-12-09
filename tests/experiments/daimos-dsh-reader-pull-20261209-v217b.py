#!/usr/bin/env python3
"""V217 reader pull with admission-bounded physical-line reservation."""
from pathlib import Path
import subprocess
import sys
repo, root=map(Path,sys.argv[1:])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-reader-pull-20261209-v217.py')),str(repo),str(root)],
    check=True)
p=root/'userland/dsh/dsh_postfix_parse_v197.c'
s=p.read_text()
needle='        if(need<=p->capacity) return 1;\n        if(need>PF62_MAX_WORDS) return 0;'
assert needle in s
s=s.replace(needle,'''        if(need<=p->capacity) return 1;
        /* The line preflight knows the upper bound for all tokens
         * admitted so far. Reserve at most that bound, not a second
         * input extent or a fixed worst-case buffer. */
        i=(int)p->input->script->ntokens*2;
        if(i>p->max_nodes) i=p->max_nodes;
        i+=(int)p->input->script->words;
        if(i>need) need=i;
        if(need>(int)PF62_MAX_WORDS) return 0;''',1)
p.write_text(s)
