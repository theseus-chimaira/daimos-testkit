#!/usr/bin/env python3
"""On-demand tags with one protection bit and no wildcard remapping."""
from pathlib import Path
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-tagged-pattern-20261209-v230.py')),str(src),str(dst),'view'],check=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
s=s.replace('#define DSH_STAR_V230 128\n#define DSH_ANY_V230 129',
    "#define DSH_STAR_V230 ('*'|128)\n#define DSH_ANY_V230 ('?'|128)")
s=s.replace("return ch=='*'?DSH_STAR_V230:DSH_ANY_V230;","return ch|128;")
s=s.replace('if (ch >= DSH_STAR_V230)','if (ch & 128)')
p.write_text(s)
