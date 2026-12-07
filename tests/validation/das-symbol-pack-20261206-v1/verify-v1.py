"""Verify the exact V16/V17 native qualification artifacts.

Incomplete suites and failed probes are never counted as acceptance.
Use --checkpoint to display incomplete results without treating them
as success. The original timed-out stress run remains separate.
"""
import argparse
from pathlib import Path
import re
import struct

OBS=re.compile(r"DASOBS V1 slot=(\d+) vm=(\d+) own_peak=(\d+) "
               r"sp_initial=(\d+) sp_max=(\d+) insn=(\d+) bad=(\d+)")
SUITES={"expr":18, "mixed":2, "regression":21, "stress":63,
        "symbol":4, "literal":4, "startup":10}

def check_image(directory, vm, window):
    words=struct.unpack("<2Q",(directory/"das.dxr").read_bytes()[:16])
    image=words[1]>>18
    bss=words[1]&0o77777
    logical=image+bss+1024+16
    assert (logical+1023)//1024*1024==vm
    bundle=(directory/"DOVL02").read_bytes()
    assert len(bundle)%8==0
    # DOVL02 header stores window capacity in RH of word 2.
    assert struct.unpack_from("<Q",bundle,16)[0]&0o777777==window
    return logical

def verify(work, kernel_map, version):
    vm=15360 if version==16 else 14336
    peak=vm+328
    pair=work/("build-v5" if version==16 else "build-v9")
    window=10504 if version==16 else 10299
    logical=check_image(pair,vm,window)
    print("V%d: logical=%d VM=%d direct_peak_target=%d"%(version,logical,vm,peak))
    expected=dict(SUITES)
    if version==17:
        expected["lexer"]=4
    done=0
    count=0
    ok=True
    for name,total in expected.items():
        run=work/("%s-v%d"%(name,version))/"guest-v1"
        if name=="stress" and version==16:
            run=work/"stress-v16-retry"/"guest-v1"
        p=run/"run/results.tsv"
        rows=p.read_text().splitlines() if p.exists() else []
        passed=sum(line.startswith("PASS\t") for line in rows)
        complete=len(rows)==total and passed==total
        done+=passed
        count+=total
        obs=[]
        if (run/"run/simh.log").exists():
            obs=[tuple(map(int,m.groups())) for m in
                 OBS.finditer((run/"run/simh.log").read_text())]
        for _,size,owned,initial,sp,insn,bad in obs:
            assert size==vm and owned==peak and not bad
            assert vm-1024-1<=initial<=sp<vm
        # The observer may be absent on plain functional suites.
        if complete and name=="regression":
            assert len(obs)==10
        if complete:
            assert (run/"build/kcore.map").read_bytes()==kernel_map
            for f in ("das.dxr","DOVL02"):
                assert (run/"build/external/das"/f).read_bytes()==(pair/f).read_bytes()
        print(name, "%d/%d"%(passed,total), "exits",len(obs),
              "stack",max([x[4]-x[1]+1025 for x in obs] or [0]),
              "user_insn",sum(x[5] for x in obs),
              "complete" if complete else "INCOMPLETE")
        ok=ok and complete
    print("total",done,"/",count,"QUALIFIED" if ok else "NOT QUALIFIED")
    return ok

if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("work",type=Path)
    p.add_argument("kernel_map",type=Path)
    p.add_argument("--version",type=int,choices=(16,17),required=True)
    p.add_argument("--checkpoint",action="store_true")
    a=p.parse_args()
    ok=verify(a.work,a.kernel_map.read_bytes(),a.version)
    raise SystemExit(0 if ok or a.checkpoint else 1)
