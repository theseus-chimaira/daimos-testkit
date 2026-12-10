#!/usr/bin/env python3
"""V37 scratch threshold comparison; wide packet admission unchanged."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);n=int(sys.argv[3]);assert 31<=n<=48
shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh.h';s=p.read_text();old='#define DSH_RUN_LOCAL_WORDS    48U';assert s.count(old)==1;p.write_text(s.replace(old,'#define DSH_RUN_LOCAL_WORDS    %dU'%n))
