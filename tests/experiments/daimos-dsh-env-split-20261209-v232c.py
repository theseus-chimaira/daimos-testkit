#!/usr/bin/env python3
"""Use the existing bounded range checks instead of checking lengths twice."""
from pathlib import Path
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-env-split-20261209-v232.py')),str(src),str(dst),'native-find'],check=True)
p=dst/'userland/dsh/dsh_s6.c'
s=p.read_text()
old='''        if(eq>=len || eq>DSH_S6_MAX_CHARS ||
            len-eq-1U>DSH_S6_MAX_CHARS) return -1;'''
assert old in s
s=s.replace(old,'''        if(eq>=len) return -1;''',1)
p.write_text(s)
