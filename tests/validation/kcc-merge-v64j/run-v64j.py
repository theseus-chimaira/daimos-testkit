#!/usr/bin/env python3
"""Actual merged host preprocessing and mocked native phase transition."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import subprocess as sp
import tempfile

here=Path(__file__).resolve().parent
kit=Path(os.environ.get("PDP10_TESTKIT_REPO",
                        Path.home()/"git/pdp10-testkit")).resolve()
spec=importlib.util.spec_from_file_location(
    "lex_harness",kit/"misc/validation/kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec);spec.loader.exec_module(f)
h=f.h
w=Path(tempfile.mkdtemp(prefix="kcc-merge-test-v64j.",dir=h.TMP))
f.W=h.WORK=w
print("Evidence:",w,flush=True)
cc=os.environ.get("HOSTCC","cc")
common=[cc,"-std=c99","-O0","-funsigned-char","-DHOST_DAIMOS=1",
        "-DHOST_UNIX=0","-DKCC_PHASE_CPP=1","-DKCC_NATIVE_MERGED_V64J=1"]
h.run(common+["-I"+str(h.CAND),"-I"+str(here/"host"),
              *[x+".c" for x in h.SOURCES["cpp"].split()],
              "runtime/daimos-driver.c",here/"host/mock-v64j.c",
              "-Wl,--wrap=fopen","-Wl,--wrap=fclose","-o",w/"KCC"],
      h.CAND,w/"build.log")
(w/"KCPP").symlink_to("KCC")
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    list(pool.map(h.build,[("base-cpp",h.BASE,"cpp"),
                           ("base-parse",h.BASE,"parse"),
                           ("cand-parse",h.CAND,"parse")]))
source=b"unsigned f(unsigned x){return x+VALUE;}\n"
def run(name,args,rc,env=None):
    d=w/name;d.mkdir()
    (d/"SRC.C").write_bytes(source)
    (d/"BAD.C").write_text('#error expected failure\n')
    (d/"FATAL.C").write_text("#error expected failure\n"*60)
    r=sp.run([str(x) for x in args],cwd=d,stdout=sp.PIPE,stderr=sp.PIPE,
             env=dict(os.environ,**(env or {})),timeout=15)
    (d/"stdout").write_bytes(r.stdout);(d/"stderr").write_bytes(r.stderr)
    assert r.returncode==rc,(name,r.returncode,r.stderr)
    assert not list(d.glob("KCC0*.KPT")) and not list(d.glob("KCC0*.KIR")) and not list(d.glob("KCC0*.KP2")),name
    return d

opts=["-PGNU99","-X=PDP6","-M=GAS","-DVALUE=42"]
d=run("merged",[w/"KCC","-N","-S","-O","OUT.S",*opts,"SRC.C"],126)
av=(d/"exec.log").read_text().splitlines()
assert av==["/OPTION/BASE/LIBEXEC/KCC/KPARSE","KPARSE",
    "-R=/SCRATCH/KCC012345.KIR","-X=/SCRATCH/KCC012345.KP2",
    "-Y=OUT.S","-T=PDP6","-PGNU99","-T=PDP6","-M=GAS","-Z",
    "/SCRATCH/KCC012345.KPT"],av
assert (d/"captured.kpt").read_bytes()[:4]==b"KPTB"
# Compare the actual preprocessor token output with old standalone.
old=run("old",[w/"base-cpp",*opts,"SRC.C"],0)
assert (old/"stdout").read_bytes()==(d/"captured.kpt").read_bytes()
for name,cmd in (("alias",[w/"KCPP"]),("explicit",[w/"KCC","-KPT"])):
    a=run(name,cmd+opts+["SRC.C"],0)
    assert (a/"stdout").read_bytes()==(old/"stdout").read_bytes()
    assert not (a/"exec.log").exists()
# Use exact forwarded options including uppercase -Z. Compare KIR with
# the old hosted parse phase using the intended lowercase switches.
kp=d/"captured.kpt"
for v,opts2 in (("base",["-Pgnu99","-x=pdp6","-m=gas","-n"]),
                ("cand",["-PGNU99","-T=PDP6","-M=GAS","-Z"])):
    h.run([w/(v+"-parse"),*opts2,"-S",kp,"-o",d/(v+".kir")],
          h.BASE,d/(v+".log"))
assert (d/"base.kir").read_bytes()==(d/"cand.kir").read_bytes()
print("PASS merged KPT identity, standalone aliases, exact EXEC ABI and -Z KIR",flush=True)
for name,opts2,env in (
    ("missing",["MISSING.C"],{}),
    ("bad",["BAD.C"],{}),
    ("fatal",["FATAL.C"],{}),
    ("open",["SRC.C"],{"FAIL_OPEN":"1"}),
    ("close",["SRC.C"],{"FAIL_CLOSE":"1"}),
    ("target",["-X=KI10","SRC.C"],{})):
    a=run(name,[w/"KCC","-O","OUT.S",*opts2],1,env)
    assert not (a/"exec.log").exists(),name
assert b"Fatal error: Too many errors" in (w/"fatal/stderr").read_bytes()
print("PASS missing source, preprocessing/fatal failure, open/close failure, unsupported target",flush=True)
a=run("other-target",[w/"KCC","-KPT","-X=KI10","SRC.C"],0)
assert (a/"stdout").read_bytes()[:4]==b"KPTB" and not (a/"exec.log").exists()
print("PASS standalone non-PDP6 target",flush=True)
a=run("output-limit",[w/"KCC","-O","A"*100,"SRC.C"],126)
assert not (a/"exec.log").exists()
a=run("many-args",[w/"KCC",*["-PGNU99"]*11,"SRC.C"],2)
assert not (a/"exec.log").exists()
print("PASS argument limits before scratch creation",flush=True)
