#!/usr/bin/env python3
"""Compare nonlinear switch relocation and execute target dispatch."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import re
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "lex_harness", HERE.parent / "kcc-lex-float-v63k/run-v63k.py")
f = importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h = f.h
W = Path(tempfile.mkdtemp(prefix="kcc-switch-relocate-v63p.", dir=h.TMP))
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
           "--workdir",directory,"--name","switch-v63p","--expect","__test_exit=0",
           support/"crt0-upstream-v1.s",asm,support/"exit-v1.s",
           support/"abort-v1.s"],h.BASE,log,fail=fail)
    if fail:
        assert "__test_exit: got 000000000001" in log.read_text(),log

def compile_pair(src, target, mode, d):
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
        h.run(args,h.BASE,d/(v+".gen.log"))
        h.run([W/(v+"-opt"),kp,"-R="+str(asm)],h.BASE,d/(v+".opt.log"))
    return d/"cand.s"

def records(data):
    assert data[:7]==b"KPCODED"
    assert int.from_bytes(data[7:12],"big")==13
    i=37
    while i<len(data):
        kind=int.from_bytes(data[i:i+5],"big")
        n=int.from_bytes(data[i+5:i+10],"big")
        end=i+10+5*n
        assert end<=len(data)
        yield i,kind,[int.from_bytes(data[j:j+5],"big")
                      for j in range(i+10,end,5)],end
        i=end
    assert i==len(data)

def malformed():
    data=(W/"dense-pdp6-O/cand.kp").read_bytes()
    a,kind,words,b=next(r for r in records(data) if r[1]==26)
    assert words[4]==200 and len(words)==405
    def mutate(i,v):
        w=words[:];w[i]=v
        return w
    variants=[words[:-1], mutate(0,0), mutate(0,15),
              mutate(1,14), mutate(1,words[0]),
              mutate(2,0), mutate(2,2147483647), mutate(3,0),
              mutate(4,5), mutate(4,514), mutate(6,0),
              mutate(6,262143)]
    for i,w in enumerate(variants):
        p=W/("bad%d.kp"%i)
        rec=b"".join(v.to_bytes(5,"big") for v in [kind,len(w),*w])
        p.write_bytes(data[:a]+rec+data[b:])
        h.run([W/"cand-opt",p,"-R="+str(p.with_suffix(".s"))],
              h.BASE,p.with_suffix(".log"),fail=True)
    for version,src in (("base",W/"dense-pdp6-O/cand.kp"),
                        ("cand",W/"dense-pdp6-O/base.kp")):
        p=W/("mixed-"+version)
        h.run([W/(version+"-opt"),src,"-R="+str(p.with_suffix(".s"))],
              h.BASE,p.with_suffix(".log"),fail=True)
    print("PASS",len(variants),"malformed switch records and two version rejections",flush=True)

def build(task):
    name,root,phase=task
    if name=="cand-opt":
        args=[os.environ.get("HOSTCC","cc"),"-std=c99","-O0",
              "-funsigned-char","-DHOST_DAIMOS=1","-DHOST_UNIX=0",
              "-DKCC_PHASE_OPT=1"]
        args += [x+".c" for x in h.SOURCES[phase].split() if x!="ccasmb"]
        h.run(args+[h.STUB,"-o",W/name],root,W/(name+".log"))
        print("built",name,flush=True)
    else:
        h.build(task)

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(build,jobs))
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
    nested.write_text((HERE.parent/"kcc-switch-v63o/nested-v63o.c").read_text(),encoding="ascii")
    fixtures.append(nested)
    pressure=W/"pressure.c"
    pressure.write_text((HERE/"pressure-v63p.c").read_text(),encoding="ascii")
    fixtures.append(pressure)
    tested=guests=0
    for target in ("pdp6","ki10"):
        for src in fixtures:
            for mode in ("-O","-n"):
                d=W/("%s-%s-%s"%(src.stem,target,mode[1:]))
                asm=compile_pair(src,target,mode,d)
                if target=="pdp6":
                    guest(asm,d/"guest")
                    guests+=1
                    if asm.read_bytes()!=(d/"base.s").read_bytes():
                        guest(d/"base.s",d/"guest-base")
                tested+=1
                print("PASS",src.stem,target,mode,flush=True)
    malformed()
    # The complete source corpus still needs identical lexical and semantic
    # streams. Backend differences are allowed because hash dispatch changed.
    same=changed=0
    sizes=[0,0]; lines=[0,0]; switches=0
    for source in sorted(h.BASE.glob("*.c")):
        for mode in ("-O","-n"):
            d=W/("source-%03d"%(same+changed+1))
            asm=compile_pair(source,"pdp6",mode,d)
            for i,v in enumerate(("base","cand")):
                sizes[i]+=(d/(v+".kp")).stat().st_size
                lines[i]+=len((d/(v+".s")).read_text().splitlines())
            switches+=sum(r[1]==26 for r in records((d/"cand.kp").read_bytes()))
            if asm.read_bytes()==(d/"base.s").read_bytes(): same+=1
            else: changed+=1
            print("source",source.name,mode,"identical" if asm.read_bytes()==(d/"base.s").read_bytes() else "changed",flush=True)
    print("PASS",tested,"switch pairs;",guests,"candidate PDP6 runs;",
          same,"identical source pairs;",changed,"changed source pairs;",
          switches,"switch records; KPCODE bytes",sizes,"assembly lines",lines,flush=True)

if __name__=="__main__":
    main()
