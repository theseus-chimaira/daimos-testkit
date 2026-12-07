"""Verify matching native images, kernel maps and SIMH results."""
from pathlib import Path
import argparse
import re
import struct

OBS=re.compile(r"DASOBS V1 slot=(\d+) vm=(\d+) own_peak=(\d+) "
    r"sp_initial=(\d+) sp_max=(\d+) insn=(\d+) bad=(\d+)")
p=argparse.ArgumentParser(description=__doc__)
p.add_argument("work",type=Path)
p.add_argument("kernel_map",type=Path)
p.add_argument("--checkpoint",action="store_true")
a=p.parse_args()
w=a.work
kernel=a.kernel_map.read_bytes()
ok=True
total=passed=0
for name,count,observed in (("opcode-v17",4,2),("opcode-v18",4,2),
                            ("regression-v18",21,10),("startup-v18",10,5),
                            ("stress-v18",63,0)):
    root=w/name/"guest-v1"
    rows=root/"run/results.tsv"
    log=root/"run/simh.log"
    rows=rows.read_text().splitlines() if rows.exists() else []
    good=sum(l.startswith("PASS\t") for l in rows)
    complete=good==len(rows)==count
    if name!="opcode-v17":
        total+=count;passed+=good
    pair=w/("baseline-v17" if name=="opcode-v17" else "build-v4")
    obs=[tuple(map(int,m.groups())) for m in OBS.finditer(log.read_text())] if log.exists() else []
    for _,vm,owned,initial,sp,insn,bad in obs:
        assert vm==14336 and owned==14664 and not bad
        assert vm-1025<=initial<=sp<vm
    if complete:
        assert (root/"build/kcore.map").read_bytes()==kernel
        for f in ("das.dxr","DOVL02"):
            assert (root/"build/external/das"/f).read_bytes()==(pair/f).read_bytes()
        assert len(obs)==observed
    print(name,"%d/%d"%(good,count),"exits",len(obs),
          "stack",max([x[4]-x[1]+1025 for x in obs] or [0]),
          "growth",max([x[4]-x[3] for x in obs] or [0]),
          "user_insn",sum(x[5] for x in obs),
          "complete" if complete else "INCOMPLETE")
    ok=ok and complete
h=struct.unpack("<2Q",(w/"build-v4/das.dxr").read_bytes()[:16])
assert (h[1]>>18)+(h[1]&0o77777)+1040==13862
print("V18 total",passed,"/",total,"QUALIFIED" if ok else "NOT QUALIFIED")
raise SystemExit(0 if ok or a.checkpoint else 1)
