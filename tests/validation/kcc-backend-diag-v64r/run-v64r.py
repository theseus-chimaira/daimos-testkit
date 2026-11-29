#!/usr/bin/env python3
"""Compare bounded diagnostics and verify oversized native messages."""
import os
from pathlib import Path
import subprocess as sp
import tempfile
here=Path(__file__).resolve().parent
tmp=Path(os.environ.get("TMPDIR",str(Path.home()/"tmp")))
tmp.mkdir(parents=True,exist_ok=True)
w=Path(tempfile.mkdtemp(prefix="kcc-backend-diag-test-v64r.",dir=tmp))
print("Evidence:",w,flush=True)
base=Path(os.environ["KCC_BASE_SOURCE"]).resolve()
cand=Path(os.environ["KCC_SOURCE"]).resolve()
build=Path(os.environ["KCC_NATIVE_BUILD"]).resolve()
host=Path(os.environ["KCC_HOST"]).resolve()
home=Path.home()
daimos=Path(os.environ.get("DAIMOS_SOURCE",home/"git/DAIMOS"))
support=home/"git/pdp10-testkit/support"
prefix=Path(os.environ["PDP10_PREFIX"])
fixture=here/"fixture-v64r.c"
phase=os.environ.get("KCC_DIAG_PHASE","GEN")
assert phase in ("GEN","OPT")
results=[]
for root in (base,cand):
    exe=w/("base" if root==base else "cand")
    sp.run([os.environ.get("HOSTCC","cc"),"-std=c99","-O0",
            "-DHOST_DAIMOS=1","-DHOST_UNIX=0","-DKCC_PHASE_"+phase+"=1",
            "-I"+str(root),fixture,root/"ccerr.c","-o",exe],check=True)
    r=sp.run([exe],capture_output=True,check=True)
    results.append((r.stdout,r.stderr))
    exe.with_suffix(".out").write_bytes(r.stdout)
    exe.with_suffix(".err").write_bytes(r.stderr)
assert results[0]==results[1],results
r=sp.run([w/"cand","long"],capture_output=True,check=True)
extra=b"? KCC - "+bytes(97+i%26 for i in range(3500))+b"\n"
assert r.stdout==results[0][0] and r.stderr==results[0][1]+extra
print("PASS host diagnostic bytes and 3500-character message",flush=True)
def literal(data):
    return '"'+''.join(chr(x) if 32<=x<127 and x not in (34,63,92)
                       else "\\%03o"%x for x in data)+'"'
(w/"expected-v64r.h").write_text(
    "static char expected_out[]="+literal(results[0][0])+";\n"+
    "static char expected_err[]="+literal(results[0][1])+";\n")
src=w/"fixture.c"
src.write_bytes(fixture.read_bytes())
incs=[str(daimos/"userland/libc")]
incs += [str(daimos/"system/kernel"/n)
         for n in ("boot","core","drivers","fs","mm","modules","proc","storage")]
cmd=[host,"-Pgnu99","-O","-x=pdp6","-m=gas","-DHOST_DAIMOS=1",
     "-DHOST_UNIX=0","-DKCC_PHASE_"+phase+"=1","-I.","-I"+str(w),
     "-Iself/include/","-Hself/include/",*["-I"+i for i in incs],
     "-I"+str(prefix/"include"),"-S",src,"-o",w/"fixture.s"]
with (w/"build.log").open("wb") as log:
    sp.run(cmd,cwd=cand,stdout=log,stderr=sp.STDOUT,check=True)
cmd=[prefix/"bin/p10run","--machine","pdp6","--mode","deposit",
     "--exec-mode","step","--step-limit","3000000","--timeout","35",
     "--workdir",w/"guest","--name","diag-v64r","--expect","__test_exit=0",
     support/"crt0-upstream-v1.s",w/"fixture.s",build/("ccerr-"+phase.lower()+".s"),
     build/"runtime/daimos-bootstrap-parse-v63w.s",
     support/"exit-v1.s",support/"abort-v1.s"]
with (w/"guest.log").open("wb") as log:
    sp.run(cmd,stdout=log,stderr=sp.STDOUT,check=True)
print((w/"guest.log").read_text())
