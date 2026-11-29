#!/usr/bin/env python3
"""Independent all-key mapping oracle and target escape regression."""
import importlib.util
import os
from pathlib import Path
import subprocess as sp
import tempfile

here=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",here.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec); spec.loader.exec_module(f)
h=f.h
w=Path(tempfile.mkdtemp(prefix="kcc-escape-core-test-v64b.",dir=h.TMP))
f.W=h.WORK=w
print("Evidence:",w,flush=True)
# Exhaustive mapping against independent ASCII values.
src=w/"map.c"
src.write_text('#include "ccescape-v64b.h"\n'
               '#include <stdio.h>\n'
               'int main(void){int i;for(i=-1;i<=511;++i)'
               'printf("%d\\n",simple_escape_v64b(i));return 0;}\n')
sp.run(["cc","-std=c99","-I"+str(h.CAND),src,"-o",w/"map"],check=True)
actual=list(map(int,sp.check_output([w/"map"],text=True).splitlines()))
expected=dict(zip(map(ord,"abfnrtv"),[7,8,12,10,13,9,11]))
expected.update({x:x for x in [34,39,63,92]})
assert actual==[expected.get(i,-1) for i in range(-1,512)]
print("PASS 513 escape keys",flush=True)
# Compile each version with the actual compact phases.
import concurrent.futures
jobs=[(v+"-"+p,s,p) for v,s in (("base",h.BASE),("cand",h.CAND)) for p in ("cpp","parse")]
jobs += [("gen",h.CAND,"gen"),("opt",h.CAND,"opt")]
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    list(pool.map(h.build,jobs))
for mode in ("-O","-n"):
    d=w/mode[1:];d.mkdir()
    src=d/"test.c";src.write_bytes((here/"fixture-v64b.c").read_bytes())
    for v in ("base","cand"):
        kp=d/(v+".kpt");kir=d/(v+".kir")
        f.cpp(src,v,mode,"pdp6",kp)
        f.parse(kp,v,mode,"pdp6",kir)
        common=d/"input.kir";common.write_bytes(kir.read_bytes())
        f.assemble(common,mode,d/(v+".s"))
    for ext in (".kpt",".kir",".kp",".s"):
        assert (d/("base"+ext)).read_bytes()==(d/("cand"+ext)).read_bytes(),ext
    h.run([Path(os.environ["PDP10_PREFIX"])/"bin/p10run",
           "--machine","pdp6","--mode","deposit","--exec-mode","step",
           "--step-limit","3000000","--timeout","35","--workdir",d/"guest",
           "--name","escape-v64b","--expect","__test_exit=0",
           f.support/"crt0-upstream-v1.s",d/"cand.s",
           f.support/"exit-v1.s",f.support/"abort-v1.s"],h.BASE,d/"guest.log")
    print("PASS phase bytes and PDP-6 execution",mode,flush=True)
