#!/usr/bin/env python3
"""Single-pass pull with small bounded output allocation quantum."""
from pathlib import Path
import subprocess
import sys
repo,root=map(Path,sys.argv[1:])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-single-pass-20261209-v218.py')),str(repo),str(root)],
    check=True)
p=root/'userland/dsh/dsh_postfix_parse_v197.c'
s=p.read_text()
a=s.index('        /* The line preflight knows')
b=s.index('        if(need>(int)PF62_MAX_WORDS)',a)
s=s[:a]+'''        /* At most seven spare words, independent of input length.
         * PF62_MAX_WORDS is a multiple of eight. */
        need=(need+7)&~7;
'''+s[b:]
s=s.replace('        script->words+=(unsigned int)n+separator;\n','')
p.write_text(s)
