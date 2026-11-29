#!/usr/bin/env python3
"""Exercise target-word switch dispatch and bounded case workspace."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import re
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "lex_harness", HERE.parent / "kcc-lex-float-v63k/run-v63k.py")
f = importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h = f.h
W = Path(tempfile.mkdtemp(prefix="kcc-switch-v63o.", dir=h.TMP))
f.W = h.WORK = W
support = f.support
MIN = -(1 << 35)
MAX = (1 << 35) - 1

def cval(v):
    return "(-34359738367-1)" if v == MIN else str(v)

def fixture(name, values, missing, unsigned=False):
    """Use Python's integer oracle, independent of KCC's switch planner."""
    src = W / (name + ".c")
    typ = "unsigned int" if unsigned else "int"
    def spelling(v):
        return str(v & ((1 << 36)-1)) + "U" if unsigned else cval(v)
    lines = ["static int dispatch(%s x) { switch(x) {" % typ]
    lines += ["case %s: return %d;" % (spelling(v), i+1)
              for i,v in enumerate(values)]
    lines += ["default: return 0; }}",
              "static %s probes[] = {" % typ]
    pairs = [(v,i+1) for i,v in enumerate(values)]
    pairs += [(v,0) for v in missing if v not in values]
    lines += [spelling(v)+"," for v,_ in pairs]
    lines += ["};", "static int results[] = {"]
    lines += [str(result)+"," for _,result in pairs]
    lines += ["};", "int main(void) { int i;",
              "for(i=0;i<sizeof(results)/sizeof(results[0]);++i)",
              " if(dispatch(probes[i])!=results[i])return 1;",
              "return 0;}"]
    src.write_text("\n".join(lines)+"\n", encoding="ascii")
    return src

def guest(asm, directory, fail=False):
    p10run = Path(os.environ["PDP10_PREFIX"])/"bin/p10run"
    log = directory.with_suffix(".log")
    h.run([p10run,"--machine","pdp6","--mode","deposit",
           "--exec-mode","step","--step-limit","3000000","--timeout","35",
           "--workdir",directory,"--name","switch-v63o","--expect","__test_exit=0",
           support/"crt0-upstream-v1.s",asm,support/"exit-v1.s",
           support/"abort-v1.s"],h.BASE,log,fail=fail)
    if fail:
        assert "__test_exit: got 000000000001" in log.read_text(),log

def compile_pair(src, target, mode, d, badbase=False):
    d.mkdir()
    kpt,kir = d/"input.kpt",d/"input.kir"
    f.cpp(src,"base",mode,target,kpt)
    f.parse(kpt,"base",mode,target,kir)
    oldkir = kir.read_bytes()
    oldkpt = kpt.read_bytes()
    f.cpp(src,"cand",mode,target,kpt)
    assert oldkpt==kpt.read_bytes()
    f.parse(kpt,"cand",mode,target,kir)
    assert oldkir==kir.read_bytes()
    for v in ("base","cand"):
        kp,asm = d/(v+".kp"),d/(v+".s")
        args = [W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                kir,"-R="+str(kp)]
        if v=="base" and badbase:
            # The dense-table overflow corrupts the baseline frame.
            with (d/"base.gen.log").open("wb") as out:
                try:
                    r=subprocess.run([str(x) for x in args],cwd=h.BASE,
                                     stdout=out,stderr=out,timeout=10)
                except subprocess.TimeoutExpired:
                    print("baseline dense overflow: timeout",flush=True)
                    continue
            assert r.returncode != 0, (src,mode,target,r.returncode)
            print("baseline dense overflow: exit",r.returncode,flush=True)
            continue
        h.run(args,h.BASE,d/(v+".gen.log"))
        h.run([W/(v+"-opt"),kp,"-R="+str(asm)],h.BASE,d/(v+".opt.log"))
    return d/"cand.s"

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    fixtures=[
        fixture("dense",list(range(0,600,3)),list(range(600))),
        fixture("maximum",list(range(513)),[-1,513,514,MIN,MAX]),
        fixture("boundary",[MIN,MAX,0,6,17,-23],[5,-1,MIN+1,MAX-1]),
        fixture("upper",[MAX-i for i in range(7)],[MAX-7,MIN,0]),
        fixture("lower",[MIN+i for i in range(7)],[MIN+7,MAX,0]),
        fixture("unsigned",[MIN,MAX,0,6,17,-23],[5,-1,MIN+1,MAX-1],True),
        fixture("hashpow2",[-80,1,18,35,52,69,86,103],[-1,MIN,MAX,8,7,9]),
        fixture("hashdiv",[0,101,-202,303,-404,505],[MIN,MAX,1,-1,506]),
        fixture("split",[-1000,-100,100,1000,10000,-10000],[MIN,MAX,1,-1]),
        fixture("linear",[MIN,MAX,-1,1,0],[MIN+1,MAX-1,2,-2]),
    ]
    nested=W/"nested.c"
    nested.write_text((HERE/"nested-v63o.c").read_text(),encoding="ascii")
    fixtures.append(nested)
    tested=guests=0
    for target in ("pdp6","ki10"):
        for src in fixtures:
            for mode in ("-O","-n"):
                d=W/("%s-%s-%s"%(src.stem,target,mode[1:]))
                badbase=src.stem=="dense"
                # A baseline failure is established separately for the dense
                # overflow; the candidate must not depend on its exact signal.
                asm=compile_pair(src,target,mode,d,badbase)
                if target=="pdp6":
                    guest(asm,d/"guest")
                    guests+=1
                    if src.stem=="boundary":
                        guest(d/"base.s",d/"guest-base",fail=True)
                tested+=1
                print("PASS",src.stem,target,mode,flush=True)
    # The complete source corpus still needs identical lexical and semantic
    # streams. Backend differences are allowed because hash dispatch changed.
    same=changed=0
    for source in sorted(h.BASE.glob("*.c")):
        for mode in ("-O","-n"):
            d=W/("source-%03d"%(same+changed+1))
            asm=compile_pair(source,"pdp6",mode,d)
            if asm.read_bytes()==(d/"base.s").read_bytes(): same+=1
            else: changed+=1
            print("source",source.name,mode,"identical" if asm.read_bytes()==(d/"base.s").read_bytes() else "changed",flush=True)
    print("PASS",tested,"switch pairs;",guests,"candidate PDP6 runs;",
          same,"identical source pairs;",changed,"changed source pairs",flush=True)

if __name__=="__main__":
    main()
