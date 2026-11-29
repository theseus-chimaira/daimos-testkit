#!/usr/bin/env python3
"""Verify identical streams across phase-specific source pruning."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile
import subprocess

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",HERE.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
h=f.h
W=Path(tempfile.mkdtemp(prefix="kcc-vlaword-v64y.",dir=h.TMP))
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
           "--workdir",directory,"--name","vlaword-v64y","--expect","__test_exit=0",
           crt,asm,support/"exit-v1.s",support/"abort-v1.s",
           *([h.CAND/"runtime/kccrt-dfadd-v62a.s",h.CAND/"runtime/kccrt-dfcore-v62a.s",
              h.CAND/"runtime/kccrt-dfdiv-v62a.s",h.CAND/"runtime/kccrt-dfmul-v62a.s"]
             if "fixture-v64t" in directory.name else [])],
          h.BASE,directory.with_suffix(".log"))

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    def build(task):
        name, root, phase = task
        if name != "cand-gen":
            return h.build(task)
        args=[os.environ.get("HOSTCC","cc"),"-std=c99","-O0",
              "-funsigned-char","-DHOST_DAIMOS=1","-DHOST_UNIX=0",
              "-DKCC_PHASE_GEN=1"]
        args += [p+".c" for p in h.SOURCES[phase].split() if p!="cctype"]
        h.run(args+[h.STUB,"-o",W/name],root,W/(name+".log"))
        print("built compact",name,flush=True)
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(build,jobs))
    fixtures=[HERE/"wide-v64y.c",HERE/"extent-v64y.c",
              HERE.parent/"kcc-vlaconv-v64x/fixture-v64x.c",
              HERE.parent/"kcc-vlaconv-v64x/wide-v64x.c",
              regression/"kcc-vla-parameter-bounds-v61w.c"]
    if not os.environ.get("KCC_VLA_FOCUSED"):
        fixtures += [HERE.parent/"kcc-packed-v63d"/n for n in ("fixture-v63d.c","abi-v63d.c")]
        fixtures += [HERE.parent/"kcc-packed-v63e/scalar-v63e.c",
                     HERE.parent/"kcc-arith-v64t/fixture-v64t.c"]
        fixtures += [regression/n for n in (
            "kcc-wide-literal-v36b.c","kcc-size-attribute-v61n.c",
            "kcc-wide-field-boundaries-v61i.c","kcc-string-pool-v60w.c",
            "kcc-wide-constant-leaves-v61u.c","kcc-target-fp-constants-v62c.c",
            "divmod-si-edge.c","divmod-si-signed.c","divmod-si-unsigned.c",
            "kcc-byte-cast-load-v62g.c","kcc-byte-cast-packed-v62g.c",
            "kcc-integral-bitfield-v60m.c","kcc-wide-cast-oracle-v59r.c",
            "kcc-wide-shift-boundary-v61t.c","kcc-wide-mul-pressure-v59i.c",
            "kcc-df-full-arithmetic-v62a.c","pdp10-wide-arithmetic-operators-v1.c")]
    count=guests=wire_same=changed=0
    sample=None
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" and not os.environ.get("KCC_VLA_FOCUSED") else fixtures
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
                    if v=="base" and source.name=="extent-v64y.c":
                        f.parse(kpt,v,mode,target,kir,fail=True)
                        assert "Pointer operand of ++ or --" in kir.with_suffix(".parse.log").read_text()
                        continue
                    f.parse(kpt,v,mode,target,kir)
                    # The module-begin record embeds the KIR filename.
                    # Give both producers the same path for a true wire comparison.
                    common_kir=d/"input.kir"
                    common_kir.write_bytes(kir.read_bytes())
                    h.run([W/(v+"-gen"),*(["-n"] if mode=="-n" else []),
                           common_kir,"-R="+str(kp)],h.BASE,d/(v+".gen.log"))
                    h.run([W/(v+"-opt"),kp,"-R="+str(asm)],
                          h.BASE,d/(v+".opt.log"))
                assert (d/"base.kpt").read_bytes()==(d/"cand.kpt").read_bytes(),d
                # KIR7 changes its header, and valid VLA/long-long-index
                # expressions deliberately change generated code.
                same=(d/"base.s").exists() and (d/"base.s").read_bytes()==(d/"cand.s").read_bytes()
                if same: wire_same+=1
                else:
                    assert source.name in (
                        "wide-v64y.c","extent-v64y.c","fixture-v64x.c","wide-v64x.c"
                    ), ("unexpected assembly change",source,target,mode,d)
                    changed+=1
                    print("changed assembly",source.name,target,mode,flush=True)
                count+=1
                print("compared",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source.name in (
                    "wide-v64y.c","extent-v64y.c","fixture-v64x.c",
                    "kcc-vla-parameter-bounds-v61w.c","fixture-v64t.c",
                    "fixture-v63d.c","abi-v63d.c","scalar-v63e.c"):
                    guest(d/"cand.s",d/(source.stem+"-guest"));guests+=1
                    if source.name=="wide-v64y.c": sample=d
    for consumer,producer in (("base","cand"),("cand","base")):
        h.run([W/(consumer+"-gen"),sample/(producer+".kir"),
               "-R="+str(W/"mixed.kp")],h.BASE,W/(consumer+"-mixed.log"),fail=True)
    data=(sample/"cand.kir").read_bytes()
    assert data[:4]==b"KIR7"
    pos=9; nodes={}
    while pos<len(data):
        kind=int.from_bytes(data[pos:pos+5],"big")
        n=int.from_bytes(data[pos+5:pos+10],"big")
        end=pos+10+5*n
        words=[int.from_bytes(data[i:i+5],"big")
               for i in range(pos+10,end,5)]
        if kind==1: nodes={}
        if kind==4: nodes[words[0]]=words[1]
        if kind==9 and words[1] and words[2]:
            break
        pos=end
    assert kind==9 and words[1] and words[2]
    other=next(i for i,t in nodes.items() if t and t!=nodes[words[1]])
    for idx,(field,value) in enumerate(((1,other),(1,0),(2,0o377777777777))):
        bad=words[:];bad[field]=value
        kir=W/("bad-%d.kir"%idx)
        kir.write_bytes(data[:pos]+h.wire_record(kind,bad)+data[end:])
        with kir.with_suffix(".log").open("wb") as log:
            proc=subprocess.run([W/"cand-gen",kir,"-R="+str(W/"bad.kp")],
                                cwd=h.BASE,stdout=log,stderr=log)
        assert proc.returncode==1,(kir,proc.returncode)
    print("PASS",count,"KPT identities;",wire_same,"identical assembly;",changed,"changed assembly;",guests,"guest runs; 3 malformed VLA records and 2 KIR version rejections",flush=True)

if __name__=="__main__":
    main()
