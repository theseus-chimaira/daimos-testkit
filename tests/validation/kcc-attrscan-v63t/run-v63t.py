#!/usr/bin/env python3
"""KPTA streaming attribute scanner and compact keyword regression."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",HERE.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec); spec.loader.exec_module(f)
h=f.h
W=Path(tempfile.mkdtemp(prefix="kcc-attrscan-v63t.",dir=h.TMP))
f.W=h.WORK=W
support=f.support
regression=f.regression
def records(data):
    return list(f.records(data))

def kir_records(data):
    assert data[:4]==b"KIR3"
    i=9
    while i<len(data):
        k=int.from_bytes(data[i:i+5],"big")
        n=int.from_bytes(data[i+5:i+10],"big")
        end=i+10+5*n
        assert end<=len(data)
        yield k,[int.from_bytes(data[j:j+5],"big")
                 for j in range(i+10,end,5)]
        i=end
    assert i==len(data)

def lost_names(old,new):
    from collections import Counter
    # T_IDENT is 4 in KPT9/A. KPT9 attribute hints include a
    # classification octet. Keywords never had C-symbol lookups.
    def names(data):
        return Counter(p[1:] if t==254 else p
                       for _,t,p,_ in records(data) if t in (4,254))
    return names(old)-names(new)

def compare_kir(a,b,allowed):
    # Only ignored identifier records and their artificial references
    # may disappear. The typed graph, type/layout and ABI facts must
    # otherwise remain identical.
    from collections import Counter
    x=list(kir_records(a)); y=list(kir_records(b))
    refs=Counter()
    def number(w):
        u=sum(v<<(18*i) for i,v in enumerate(w))
        return u-(1<<72) if u&(1<<71) else u
    xx=[r for r in x if r[0]!=8]; yy=[r for r in y if r[0]!=8]
    assert len(xx)==len(yy)
    for (k,v),(l,w) in zip(xx,yy):
        assert k==l
        if k==3 and v!=w:
            assert v[:48]==w[:48] and v[52:]==w[52:]
            name=bytes(v[7:39]).split(b"\0")[0]
            assert allowed[name],name
            refs[name]+=number(v[48:52])-number(w[48:52])
        else: assert v==w
    def globals_by_name(rows):
        return Counter(tuple(w[1:]) for k,w in rows if k==8)
    old,new=globals_by_name(x),globals_by_name(y)
    removed=old-new; added=new-old
    # Retained globals can have a smaller final reference delta.
    for w,n in list(added.items()):
        name=bytes(w[11:]).split(b"\0")[0]
        matches=[v for v in removed if removed[v] and
                 v[:5]==w[:5] and v[9:]==w[9:]]
        assert allowed[name] and len(matches)==1,(name,w,matches)
        v=matches[0]
        assert removed[v]>=n
        removed[v]-=n
        refs[name]+=n*(number(v[5:9])-number(w[5:9]))
    count=0
    for w,n in removed.items():
        if not n: continue
        name=bytes(w[11:]).split(b"\0")[0]
        assert allowed[name] and not any(w[:11]),(name,w)
        count+=n
    for name,n in refs.items():
        assert 0<=n<=allowed[name],(name,n,allowed[name])
    return count

def diagnostics():
    cases=[
        "int __attribute__((weak)) x;",
        "int __attribute__((__alias__(\"x\"))) x;",
        "int __attribute__((foo_bar)) x;",
        "int __attribute__((unused(0x))) x;",
        "typedef int __attribute__((size(5))) t;",
        "typedef int __attribute__((size(6),size(7))) t;",
        "typedef int __attribute__((size(6+1))) t;",
        "int __attribute__ x;",
        "typedef int __attribute__((size(0x))) t;",
        "typedef int __attribute__((size(6ULL))) t;",
        "typedef int __attribute__((size(6))) __attribute__((size(7))) t;",
        "int __attribute__((\n weak,\n foo_bar)) x;",
        "int __attribute__((unused",
        "int [[__attribute__((weak))]] x;",
        "int __attribute__((unused(__attribute__((weak))))) x;",
        "int __attribute__((aligned(1),aligned(2),aligned(4))) x;",
        "int __attribute__((size(6))) x;",
        "int f(void) { return sizeof(1 __attribute__((size(6)))); }",
        "int [[unused",
    ]
    import subprocess
    for i,source in enumerate(cases):
        src=W/("diag%d.c"%i);src.write_text(source+"\n")
        d=W/("diagnostic-%02d"%i);d.mkdir()
        results=[]
        for v in ("base","cand"):
            kp=d/"input.kpt";kir=d/"input.kir"
            f.cpp(src,v,"-n","pdp6",kp)
            cmd=[W/(v+"-parse"),"-Pgnu99","-n","-x=pdp6","-m=gas",
                 "-S",kp,"-o",kir]
            r=subprocess.run([str(x) for x in cmd],cwd=h.BASE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=10)
            (d/(v+".log")).write_bytes(r.stdout)
            results.append((r.returncode,r.stdout))
        assert results[0]==results[1],(source,results)
        print("diagnostic",i,results[0][0],flush=True)

    src=W/"events.c"
    src.write_text("int __attribute__((unused,aligned(2),size(18))) x;\n")
    a,b=W/"events-base.kpt",W/"events-cand.kpt"
    f.cpp(src,"base","-n","pdp6",a)
    f.cpp(src,"cand","-n","pdp6",b)
    data=b.read_bytes()
    assert a.read_bytes()[:4]==b"KPT9" and data[:4]==b"KPTA"
    events=[p for _,t,p,_ in records(data) if t==252]
    assert events==[bytes([0]),bytes([4,4]),bytes([4,2]),bytes([5,18])],events
    start,tag,payload,end=next(r for r in records(data) if r[1]==252)
    for i,p in enumerate((b"",bytes([11]),bytes([0,1]),bytes([4]),bytes([4,3]),bytes([5,4]),bytes([9]),bytes([9,65,0,66]))):
        bad=W/("bad%d.kpt"%i)
        bad.write_bytes(data[:start]+bytes([tag])+len(p).to_bytes(2,"big")+p+data[end:])
        kir=bad.with_suffix(".kir")
        f.parse(bad,"cand","-n","pdp6",kir,fail=True)
        assert "Corrupt attribute event" in kir.with_suffix(".parse.log").read_text()
    for v,kp in (("base",b),("cand",a)):
        f.parse(kp,v,"-n","pdp6",W/("mixed-"+v+".kir"),fail=True)
    print("PASS",len(cases),"diagnostic comparisons, event oracle, eight malformed events, two version rejections",flush=True)

def guest(asm,directory):
    h.run([Path(os.environ["PDP10_PREFIX"])/"bin/p10run","--machine","pdp6",
           "--mode","deposit","--exec-mode","step","--step-limit","3000000",
           "--timeout","35","--workdir",directory,"--name","attrscan-v63t",
           "--expect","__test_exit=0",support/"crt0-upstream-v1.s",asm,
           support/"exit-v1.s",support/"abort-v1.s"],h.BASE,directory.with_suffix(".log"))

def check_unused():
    # The old scanner counted the attribute spelling as a C reference.
    # This caused an otherwise unused tentative static to be emitted.
    src=W/"unused.c"
    src.write_bytes((HERE/"unused-v63t.c").read_bytes())
    for mode in ("-O","-n"):
        d=W/("unused-"+mode[1:])
        d.mkdir()
        for v in ("base","cand"):
            kpt=d/(v+".kpt"); kir=d/(v+".kir")
            f.cpp(src,v,mode,"pdp6",kpt)
            f.parse(kpt,v,mode,"pdp6",kir)
            common=d/"input.kir"
            common.write_bytes(kir.read_bytes())
            f.assemble(common,mode,d/(v+".s"))
        assert "$unused:" in (d/"base.s").read_text()
        assert "$unused:" not in (d/"cand.s").read_text()
        assert "never used, not emitted" in (d/"cand.parse.log").read_text()
        guest(d/"cand.s",d/"guest")
        print("PASS spurious attribute reference",mode,flush=True)

def main():
    print("evidence:",W,flush=True)
    jobs=[(v+"-"+phase,src,phase) for v,src in (("base",h.BASE),("cand",h.CAND)) for phase in ("cpp","parse")]
    jobs += [("gen",h.CAND,"gen"),("opt",h.CAND,"opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build,jobs))
    diagnostics()
    check_unused()
    fixtures=[HERE/"fixture-v63t.c",HERE.parent/"kcc-keywords-v63s/fixture-v63s.c",HERE.parent/"kcc-attr-v63r/fixture-v63r.c",HERE.parent/"kcc-lex-align-v63m/quoted-v63m.c",
              HERE.parent/"kcc-lex-align-v63m/string-v63m.c"]+[regression/n for n in (
        "kcc-size-attribute-v61n.c","kcc-packed-tag-layout-v61j.c",
        "kcc-gnu-align-void-pointer-v35e.c","pdp10-aligned-typedef-v1.c")]
    count=hints=guests=rejected=removed=kpident=0; sizes=[0,0]
    for target in ("pdp6","ki10"):
        sources=fixtures+sorted(h.BASE.glob("*.c")) if target=="pdp6" else fixtures
        for source in sources:
            for mode in ("-O","-n"):
                d=W/("case-%03d"%(count+rejected+1));d.mkdir()
                src=source
                if len(str(src))>102:
                    src=d/"src.c";src.write_bytes(source.read_bytes())
                reject=source.name=="pdp10-aligned-typedef-v1.c"
                for i,v in enumerate(("base","cand")):
                    kp=d/(v+".kpt");kir=d/(v+".kir")
                    f.cpp(src,v,mode,target,kp)
                    f.parse(kp,v,mode,target,kir,fail=reject)
                    sizes[i]+=kp.stat().st_size
                hints+=sum(t==252 for _,t,p,_ in records((d/"cand.kpt").read_bytes()))
                if reject:
                    a=(d/"base.parse.log").read_text()
                    b=(d/"cand.parse.log").read_text()
                    assert a==b,(a,b)
                    assert "_Alignas not allowed on typedef declaration" in a
                    rejected+=1
                    print("baseline rejection",source.name,target,mode,flush=True)
                    continue
                allowed=lost_names((d/"base.kpt").read_bytes(),(d/"cand.kpt").read_bytes())
                removed+=compare_kir((d/"base.kir").read_bytes(),(d/"cand.kir").read_bytes(),allowed)
                common=d/"input.kir"
                for v in ("base","cand"):
                    common.write_bytes((d/(v+".kir")).read_bytes())
                    f.assemble(common,mode,d/(v+".s"))
                kpident+=((d/"base.kp").read_bytes()==(d/"cand.kp").read_bytes())
                assert (d/"base.s").read_bytes()==(d/"cand.s").read_bytes(),d
                count+=1
                print("identity",count,source.name,target,mode,flush=True)
                if target=="pdp6" and source in fixtures[:6]:
                    guest(d/"cand.s",d/"guest");guests+=1
    print("PASS",count,"graph/assembly identities;",kpident,"KPCODE identities;",removed,"unused global symbols removed;",guests,"guest runs;",
          hints,"attribute events;",rejected,"identical baseline rejections; KPT bytes",sizes,flush=True)

if __name__=="__main__":
    main()
