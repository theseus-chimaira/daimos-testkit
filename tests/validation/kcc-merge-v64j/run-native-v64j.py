#!/usr/bin/env python3
"""Native driver fixture using actual cross-built driver assembly."""
import os
from pathlib import Path
import subprocess as sp
import tempfile

here=Path(__file__).resolve().parent
tmp=Path(os.environ.get("TMPDIR",str(Path.home()/"tmp")))
w=Path(tempfile.mkdtemp(prefix="kcc-merge-native-v64j.",dir=tmp))
print("Evidence:",w,flush=True)
root=Path(os.environ["KCC_SOURCE"])
host=Path(os.environ["KCC_HOST"])
build=Path(os.environ["KCC_NATIVE_BUILD"])
prefix=Path(os.environ["PDP10_PREFIX"])
daimos=Path(os.environ.get("DAIMOS_SOURCE",Path.home()/"git/DAIMOS"))
support=Path.home()/"git/pdp10-testkit/support"
src=w/"test.c";src.write_bytes((here/"native-v64j.c").read_bytes())
incs=[daimos/"userland/libc",*[
    daimos/"system/kernel"/n for n in
    ("boot","core","drivers","fs","mm","modules","proc","storage")],
    prefix/"include"]
cmd=[host,"-Pgnu99","-O","-x=pdp6","-m=gas","-DHOST_DAIMOS=1",
     "-DHOST_UNIX=0","-Iself/include/","-Hself/include/",
     *["-I"+str(i) for i in incs],"-S",src,"-o",w/"test.s"]
with (w/"build.log").open("wb") as log:
    sp.run(cmd,cwd=root,stdout=log,stderr=sp.STDOUT,check=True)
s=(build/"runtime/daimos-driver.s").read_text()
assert s.count("\nmain:\n")==1 and s.count(".globl main\n")==1
(w/"driver.s").write_text(s.replace("\nmain:\n","\ndriver_main_v64j:\n")
                          .replace(".globl main\n",".globl driver_main_v64j\n"))
lib=daimos/"userland/libc"
cmd=[prefix/"bin/p10run","--machine","pdp6","--mode","deposit",
     "--exec-mode","step","--step-limit","3000000","--timeout","35",
     "--workdir",w/"guest","--name","merge-v64j","--expect","__test_exit=0",
     support/"crt0-upstream-v1.s",w/"test.s",w/"driver.s",
     build/"daimos-libc/libc/string.s",
     *[root/"runtime/libc"/("kcc-libc-"+n+".s")
       for n in ("strcmp","strncmp","strlen")],
     support/"exit-v1.s",support/"abort-v1.s"]
with (w/"guest.log").open("wb") as log:
    sp.run(cmd,stdout=log,stderr=sp.STDOUT,check=True)
print((w/"guest.log").read_text())
