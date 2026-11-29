#!/usr/bin/env python3
"""Numeric escape phase identity, diagnostic recovery and native oracle."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import random
import subprocess as sp
import tempfile

here=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location(
    "lex_harness",here.parent/"kcc-lex-float-v63k/run-v63k.py")
f=importlib.util.module_from_spec(spec); spec.loader.exec_module(f)
h=f.h
w=Path(tempfile.mkdtemp(prefix="kcc-inline-escape-test-v64e.",dir=h.TMP))
f.W=h.WORK=w
prefix=Path(os.environ["PDP10_PREFIX"])
print("Evidence:",w,flush=True)
jobs=[(v+"-"+p,s,p) for v,s in (("base",h.BASE),("cand",h.CAND)) for p in ("cpp","parse")]
jobs += [("gen",h.CAND,"gen"),("opt",h.CAND,"opt")]
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    list(pool.map(h.build,jobs))

def guest(asm,d,name):
    h.run([prefix/"bin/p10run","--machine","pdp6","--mode","deposit",
           "--exec-mode","step","--step-limit","3000000","--timeout","35",
           "--workdir",d/"guest","--name",name,"--expect","__test_exit=0",
           f.support/"crt0-upstream-v1.s",asm,
           f.support/"exit-v1.s",f.support/"abort-v1.s"],h.BASE,d/"guest.log")

for mode in ("-O","-n"):
    d=w/mode[1:];d.mkdir()
    src=d/"test.c";src.write_bytes((here/"fixture-v64e.c").read_bytes())
    for v in ("base","cand"):
        kp=d/(v+".kpt");kir=d/(v+".kir")
        f.cpp(src,v,mode,"pdp6",kp)
        f.parse(kp,v,mode,"pdp6",kir)
        common=d/"input.kir";common.write_bytes(kir.read_bytes())
        f.assemble(common,mode,d/(v+".s"))
    for ext in (".kpt",".kir",".kp",".s"):
        assert (d/("base"+ext)).read_bytes()==(d/("cand"+ext)).read_bytes(),ext
    guest(d/"cand.s",d,"escape-v64e")
    print("PASS phase bytes and PDP-6 execution",mode,flush=True)

# Compare real parser messages, not just scanner status. Same source and
# stream paths avoid filename-dependent diagnostics.
cases=[
    (r"int x='\x';","-Pgnu99","Need hex digit after",True),
    (r"int x='\400';","-Pc99","Char const exceeds 8 bits",True),
    (r"int x='\400';","-Pgnu99","Non-portable: char const exceeds 8 bits",False),
    (r"int x=L'\u12x';","-Pgnu99","Invalid universal character name",True),
    (r"int x=L'\uD800';","-Pgnu99","Invalid universal character name",True),
    (r"int x=L'\U00110000';","-Pgnu99","Invalid universal character name",True),
    (r"int x=L'\u0001';","-Pgnu99","Invalid universal character name",True),
    (r"int x='\u1234';","-Pgnu99","Universal character name requires wide literal",True),
    (r"int x='\q';","-Pgnu99","Unknown escape char",True),
    (r"int x=L'\x1000000000';","-Pgnu99","Hex constant overflow",True),
    (r"char *p=\"\x200\";","-Pgnu99","Escape-seq value too large for char",True),
]
# Use actual double quotes in the string-literal fixture.
cases[-1]=(cases[-1][0].replace(r'\"','"'),*cases[-1][1:])
def run_case(i,source,dialect):
    d=w/("diag%d"%i);d.mkdir()
    src=d/"test.c";src.write_text(source+"\n",encoding="ascii")
    results=[]
    for v in ("base","cand"):
        kp=d/"input.kpt";kir=d/"input.kir"
        f.cpp(src,v,"-n","pdp6",kp,dialect)
        r=sp.run([w/(v+"-parse"),dialect,"-n","-x=pdp6","-m=gas",
                  "-S",kp,"-o",kir],cwd=h.BASE,stdout=sp.PIPE,
                  stderr=sp.STDOUT,timeout=10)
        (d/(v+".log")).write_bytes(r.stdout)
        results.append((r.returncode,r.stdout))
    return results
for i,(source,dialect,message,fail) in enumerate(cases):
    a,b=run_case(i,source,dialect)
    assert a==b,(source,a,b)
    assert bool(b[0])==fail and message.encode() in b[1],(source,b)
print("PASS",len(cases),"diagnostic comparisons",flush=True)
a,b=run_case(len(cases),r'char *p="\x1000000000";',"-Pgnu99")
assert a[0] and b[0] and b"Hex constant overflow" in a[1] and b"Hex constant overflow" in b[1]
assert b"Escape-seq value too large for char" in a[1]
assert b"Escape-seq value too large for char" not in b[1]
print("PASS hosted target-word overflow recovery correction",flush=True)

# Independent Python integer oracle, executed with actual macros on
# both host and PDP-6. Include the real character classification table.
d=w/"oracle";d.mkdir()
rng=random.Random(64)
rows=[]
for count in (-1,4,8):
    for spelling in ("","0","123","AbCd","FFFFFFFFF","1000000000",
                     "123456789012345678901234567890","123g","1234!",
                     *["".join(rng.choice("0123456789abcdefABCDEF")
                              for _ in range(rng.randrange(1,35)))+"!"
                       for _ in range(24)]):
        text=""
        for c in spelling:
            if c not in "0123456789abcdefABCDEF" or count==len(text):break
            text+=c
        value=int(text,16) if text else 0
        rows.append((spelling,count,len(text),value&((1<<36)-1),
                     int(value>=1<<36),count-len(text)))
src=d/"oracle.c"
lines=['#include "cc.h"','#define CHARTABLE','#include "ccchar.h"',
       '#include "ccescape-v64e.h"',
       'static struct row { char *s; int limit, used; unsigned INT value; int over, remaining; } rows[]={']
for spelling,count,used,value,over,remaining in rows:
    lines.append('{"%s",%d,%d,0%oUL,%d,%d},'%(spelling,count,used,value,over,remaining))
lines += ['};','int main(void) { unsigned i; for(i=0;i<sizeof(rows)/sizeof(rows[0]);++i) {',
          'char *p=rows[i].s; unsigned INT v; int n=rows[i].limit,d,o=0;',
          'HEX_ESCAPE_V64E(p,v,n,d,o,1);',
          'if(p-rows[i].s!=rows[i].used || v!=rows[i].value || o!=rows[i].over || n!=rows[i].remaining) return 1;',
          '} for(i=0;i<512;++i) { char s[5],*p=s; int n; unsigned INT v;',
          "s[0]='0'+(i>>6);s[1]='0'+((i>>3)&7);s[2]='0'+(i&7);s[3]='7';s[4]=0;",
          'OCT_ESCAPE_V64E(p,v,n); if(v!=i || p!=s+3) return 2;',
          '} { char s[2],*p=s; unsigned INT v; int n=-1,d,o=0;',
          's[0]=(char)0377;s[1]=0;HEX_ESCAPE_V64E(p,v,n,d,o,1);if(p!=s || v || o) return 3;',
          '} return 0; }']
src.write_text("\n".join(lines)+"\n",encoding="ascii")
sp.run(["cc","-std=c99","-DHOST_DAIMOS=1","-DHOST_UNIX=0",
        "-DKCC_PHASE_PARSE=1","-I"+str(h.CAND),src,"-o",d/"host"],check=True)
sp.run([d/"host"],check=True)
host=Path(os.environ["KCC_HOST"])
h.run([host,"-Pgnu99","-O","-x=pdp6","-m=gas","-DHOST_DAIMOS=1",
       "-DHOST_UNIX=0","-DKCC_PHASE_PARSE=1","-I.","-Iself/include/",
       "-Hself/include/","-S",src,"-o",d/"oracle.s"],h.CAND,d/"native-build.log")
guest(d/"oracle.s",d,"numeric-oracle-v64e")
print("PASS",len(rows),"hexadecimal, 512 octal and non-ASCII cases on host and PDP-6",flush=True)
