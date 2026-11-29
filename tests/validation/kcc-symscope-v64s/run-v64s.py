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
W=Path(tempfile.mkdtemp(prefix="kcc-symscope-v64s.",dir=h.TMP))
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
           "--workdir",directory,"--name","symscope-v64s","--expect","__test_exit=0",
           crt,asm,support/"exit-v1.s",support/"abort-v1.s"],
          h.BASE,directory.with_suffix(".log"))

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND))
          for phase in ("cpp","parse","gen","opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    fixtures=[HERE.parent/"kcc-packed-v63d"/n for n in ("fixture-v63d.c","abi-v63d.c")]
    fixtures += [HERE.parent/"kcc-packed-v63e/scalar-v63e.c",
                 HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
                 HERE.parent/"kcc-lex-align-v63m/string-v63m.c",
                 HERE.parent/"kcc-lex-int-v63l/fixture-v63l.c"]
    fixtures += [regression/n for n in (
        "kcc-wide-literal-v36b.c","kcc-size-attribute-v61n.c",
        "kcc-wide-field-boundaries-v61i.c","kcc-string-pool-v60w.c",
        "kcc-wide-constant-leaves-v61u.c","kcc-target-fp-constants-v62c.c")]
    large=W/"many-v64s.c"
    large.write_text("".join(
        "int f%d(int x){static int y=%d;return x?y+x:y-1;}\n"%(i,i)
        for i in range(160))+"int main(void){return f159(1)!=160;}\n")
    fixtures.append(large)
    count=guests=wire_same=0
    large_ids=[]
    last_candidate=None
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
                for suffix in (".kpt",".kir",".s"):
                    assert (d/("base"+suffix)).read_bytes()==(d/("cand"+suffix)).read_bytes(),(d,suffix)
                if source == large:
                    for v in ("base","cand"):
                        data=(d/(v+".kp")).read_bytes()
                        pos=37; mx=0; scopes=0; peak_before_globals=0
                        graph_max=0; global_start=False
                        while pos<len(data):
                            kind=int.from_bytes(data[pos:pos+5],"big")
                            n=int.from_bytes(data[pos+5:pos+10],"big")
                            words=[int.from_bytes(data[i:i+5],"big")
                                   for i in range(pos+10,pos+10+5*n,5)]
                            if kind==2:
                                mx=max(mx,words[0]);graph_max=max(graph_max,words[0])
                            if kind==4 and not global_start:
                                global_start=True
                                peak_before_globals=max(peak_before_globals,graph_max)
                            if kind==27:
                                assert not n and not global_start
                                scopes+=1
                                peak_before_globals=max(peak_before_globals,graph_max)
                                graph_max=0
                            pos+=10+5*n
                        assert pos==len(data)
                        large_ids.append((target,mode,v,mx,scopes,peak_before_globals))
                        if v=="cand":
                            assert scopes>=161
                            last_candidate=d/(v+".kp")
                    if target=="pdp6":
                        guest(d/"cand.s",d/"large-guest");guests+=1
                wire_same += (d/"base.kp").read_bytes()==(d/"cand.kp").read_bytes()
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source in fixtures[:6]:
                    guest(d/"cand.s",d/"guest");guests+=1
    for row in large_ids: print("large module",row,flush=True)
    for i in range(0,len(large_ids),2):
        base,cand=large_ids[i:i+2]
        assert cand[5]<base[5],(base,cand)
    # Mutants: wrong length; reference a symbol just after scope reset;
    # huge undefined ID; reset after building the final global list.
    data=last_candidate.read_bytes()
    pos=37; records=[]
    while pos<len(data):
        kind=int.from_bytes(data[pos:pos+5],"big")
        n=int.from_bytes(data[pos+5:pos+10],"big")
        end=pos+10+5*n
        records.append((pos,kind,end))
        pos=end
    first=next(r for r in records if r[1]==27)
    glob=next(r for r in records if r[1]==4)
    bads=[data[:first[0]]+h.wire_record(27,[1])+data[first[2]:],
          data[:first[2]]+h.wire_record(8,[1])+data[first[2]:],
          data[:first[2]]+h.wire_record(8,[1<<35])+data[first[2]:],
          data[:glob[2]]+h.wire_record(27,[])+data[glob[2]:]]
    for i,bad in enumerate(bads):
        kp=W/("bad-%d.kp"%i);kp.write_bytes(bad)
        h.run([W/"cand-opt",kp,"-R="+str(kp.with_suffix(".s"))],
              h.BASE,kp.with_suffix(".log"),fail=True)
    for consumer,producer in (("base","cand"),("cand","base")):
        kp=W/"case-001"/(producer+".kp")
        h.run([W/(consumer+"-opt"),kp,"-R="+str(W/"mixed.s")],
              h.BASE,W/(consumer+"-mixed.log"),fail=True)
    print("PASS",count,"KPT/KIR/assembly identities;",wire_same,"identical KPCODE streams;",guests,"guest runs; 4 malformed scopes and 2 mixed versions rejected",flush=True)

if __name__=="__main__":
    main()
