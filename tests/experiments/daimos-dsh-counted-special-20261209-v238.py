#!/usr/bin/env python3
"""Use bounded one-word comparisons for the two six-character names."""
from pathlib import Path
import subprocess
import sys
src,dst=map(Path,sys.argv[1:3])
subprocess.run([sys.executable,str(Path(__file__).with_name(
    'daimos-dsh-counted-operands-20261209-v238.py')),str(src),str(dst),'compact'],check=True)
p=dst/'userland/dsh/dsh_exec.c'
s=p.read_text()
# Exactly six characters: no partial-word padding or extra words read.
a=s.index('static int\ndsh_local_set(')
s=s[:a]+'''static int
dsh_is_optind_v238(const struct dsh_s6 *name)
{
        return name->len==6U && name->words[0]==0576064515644UL;
}

'''+s[a:]
s=s.replace('dsh_s6_eq_text(name,"OPTIND")','dsh_is_optind_v238(name)').replace('dsh_s6_eq_text(name, "OPTIND")','dsh_is_optind_v238(name)')
s=s.replace('dsh_s6_eq_text(name, "OPTARG")','(name->len==6U && name->words[0]==0576064416247UL)')
p.write_text(s)
