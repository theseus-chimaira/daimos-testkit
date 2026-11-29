#!/usr/bin/env python3
"""Verify identical streams across phase-specific source pruning."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",HERE.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h=f.h
W=Path(tempfile.mkdtemp(prefix="kcc-parse-tables-v63v.",dir=h.TMP))
f.W=h.WORK=W
regression=f.regression
support=f.support

def guest(asm,directory):
    p10run=Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
    crt=support/"crt0-upstream-v1.s"
    if "__test_exit:" in asm.read_text():
        crt=f.root/"misc/kcc-regression/semantic-crt0.s"
    h.run([p10run,"--machine","pdp6","--mode","deposit",
           "--exec-mode","step","--step-limit","3000000","--timeout","35",
           "--workdir",directory,"--name","tables-v63v","--expect","__test_exit=0",
           crt,asm,support/"exit-v1.s",support/"abort-v1.s"],
          h.BASE,directory.with_suffix(".log"))

def diagnostic_table():
    # Compare every diagnostic token name, including the out-of-range
    # fallback, using each build's actual formatter.
    import subprocess
    count=0
    logs=[]
    for version,root in (("base",h.BASE),("cand",h.CAND)):
        # Include the static tokname function in an otherwise normal
        # CCERR translation unit. Garbage-collect unrelated sections.
        src=W/(version+"-names.c")
        src.write_text(
            '#include "ccerr.c"\n'
            'int main(void) { int i; for(i=-1;i<=NTOKDEFS;++i) puts(tokname(i)); return 0; }\n',
            encoding="ascii")
        exe=W/(version+"-names")
        cmd=[os.environ.get("HOSTCC","cc"),"-std=c99","-O0",
             "-ffunction-sections","-fdata-sections","-Wl,--gc-sections",
             "-DHOST_DAIMOS=1","-DHOST_UNIX=0","-DKCC_PHASE_PARSE=1",
             "-I"+str(root),src,root/"ccdata.c",root/"ccnode.c","-o",exe]
        h.run(cmd,root,W/(version+"-names.log"))
        logs.append(subprocess.check_output([exe]))
    assert logs[0]==logs[1]
    count=len(logs[0].splitlines())
    print("PASS",count,"diagnostic token names",flush=True)

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    diagnostic_table()
    fixtures=[HERE.parent/"kcc-packed-v63d"/n for n in ("fixture-v63d.c","abi-v63d.c")]
    fixtures += [HERE.parent/"kcc-packed-v63e/scalar-v63e.c",
                 HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
                 HERE.parent/"kcc-lex-align-v63m/string-v63m.c",
                 HERE.parent/"kcc-lex-int-v63l/fixture-v63l.c"]
    fixtures += [regression/n for n in (
        "kcc-wide-literal-v36b.c","kcc-size-attribute-v61n.c",
        "kcc-wide-field-boundaries-v61i.c","kcc-string-pool-v60w.c",
        "kcc-wide-constant-leaves-v61u.c","kcc-target-fp-constants-v62c.c")]
    count=guests=0
    fixtures += [HERE.parent/"kcc-attrscan-v63t/fixture-v63t.c",
                 HERE.parent/"kcc-keywords-v63s/fixture-v63s.c"]
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" else fixtures
        for source in sources:
            for mode in ("-O","-n"):
                d=W/("case-%03d"%(count+1));d.mkdir()
                src=source
                if len(str(src))>102:
                    src=d/"src.c";src.write_bytes(source.read_bytes())
                for v in ("base","cand"):
                    kpt=d/(v+".kpt");kir=d/(v+".kir")
                    kp=d/(v+".kp");asm=d/(v+".s")
                    f.cpp(src,v,mode,target,kpt)
                    f.parse(kpt,v,mode,target,kir)
                    # The module-begin record embeds the KIR filename.
                    # Give both producers the same path for a true wire comparison.
                    common_kir=d/"input.kir"
                    common_kir.write_bytes(kir.read_bytes())
                    h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                           common_kir,"-R="+str(kp)],h.BASE,d/(v+".gen.log"))
                    h.run([W/(v+"-opt"),kp,"-R="+str(asm)],
                          h.BASE,d/(v+".opt.log"))
                for suffix in (".kpt",".kir",".kp",".s"):
                    assert (d/("base"+suffix)).read_bytes()==(d/("cand"+suffix)).read_bytes(),(d,suffix)
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source in fixtures[:6]:
                    guest(d/"cand.s",d/"guest");guests+=1
    print("PASS",count,"four-stream identities;",guests,"guest runs",flush=True)

if __name__=="__main__":
    main()
