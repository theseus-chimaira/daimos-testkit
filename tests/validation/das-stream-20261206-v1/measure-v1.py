"""Summarize actual successful DAS overlay-descriptor I/O in SIMH logs."""
import argparse
from collections import Counter
from pathlib import Path
import re
import struct

def bundle_records(path):
    v=[n for n, in struct.iter_unpack("<Q", path.read_bytes())]
    count,total=v[3]>>18,v[3]&0o777777
    assert total==len(v)
    order = list(range(count))
    if v[0]==0o445766542022:
        order=[5,0,1,2,3,4]
        pos=4
        records={}
        for i in order:
            off,n,entry,check=v[pos:pos+4]
            assert off==pos+4
            records[off]=(i,n,pos)
            pos=off+n
        assert pos==total
    else:
        assert v[0]==0o445766542021
        records={}
        for i in order:
            pos=4+4*i
            off,n,entry,check=v[pos:pos+4]
            records[off]=(i,n,pos)
    return total,records

def summarize(log,bundle):
    total,recs=bundle_records(bundle)
    records={r[2] for r in recs.values()}
    runs={}
    active={}
    name=""
    for line in log.read_text().splitlines():
        if line.startswith("# ") and ("DAS -" in line or "/EXEC/DAS -" in line):
            match=re.search(r" -O /WORK/([A-Z0-9]+)\.(DXR|DOBJ)",line)
            if match: name=".".join(match.groups())
        m=re.search(r"DASIO slot=(\d+) op=(\d+) pos=(\d+) arg=(\d+) whence=(\d+) ret=([0-7]+)",line)
        if m:
            slot,op,pos,arg,whence=map(int,m.groups()[:5])
            ret=int(m.group(6),8)
            if op==1:
                assert slot not in active and ret<16
                active[slot]=dict(name=name,opens=1,closes=0,seeks=0,
                    backward=0,forward=0,back_words=0,read_calls=0,
                    read_words=0,meta_reads=0,loads=[],payload_words=0,
                    cursor=0)
            a=active[slot]
            assert pos==a["cursor"]
            if op==2:
                assert (whence==0 and ret==arg) or (whence==2 and ret==total)
                a["seeks"]+=1
                a["backward"]+=ret<pos
                a["forward"]+=ret>pos
                a["back_words"]+=max(pos-ret,0)
                a["cursor"]=ret
            elif op==3:
                assert 0<ret<=arg
                a["read_calls"]+=1
                a["read_words"]+=ret
                if pos==0 or pos in records:
                    a["meta_reads"]+=1
                    assert ret==4
                else:
                    if pos in recs:
                        a["loads"].append(recs[pos][0])
                    a["payload_words"]+=ret
                a["cursor"]+=ret
            elif op==4:
                assert ret==0
                a["closes"]+=1
        m=re.search(r"DASOBS V1 slot=(\d+) vm=(\d+) own_peak=(\d+) sp_initial=(\d+) sp_max=(\d+) insn=(\d+) bad=(\d+)",line)
        if m:
            slot,vm,peak,initial,sp,insn,bad=map(int,m.groups())
            a=active.pop(slot)
            assert a["closes"]==1 and not bad
            assert a["payload_words"]==sum(n for i in a["loads"] for _,(j,n,_) in recs.items() if i==j)
            assert a["meta_reads"]==1+len(a["loads"])
            a.update(vm=vm,peak=peak,stack=sp-vm+1025,insn=insn)
            assert a["name"] and a["name"] not in runs
            runs[a["name"]]=a
    return runs

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for n in ("v7-log","v7-bundle","v8-log","v8-bundle"):
        p.add_argument("--"+n,type=Path,required=True)
    a=p.parse_args()
    old=summarize(a.v7_log,a.v7_bundle)
    new=summarize(a.v8_log,a.v8_bundle)
    print("workload\tversion\tloads\tcold\tseeks\tbackward\tback_words\tread_calls\tread_words\tmeta_reads\tstack\tpeak\tinsn")
    for name in old:
        if name not in new:continue
        x,y=old[name],new[name]
        assert x["loads"]==y["loads"] and x["read_words"]==y["read_words"]
        for ver,z in (("V7",x),("V8",y)):
            values=[name,ver,len(z["loads"]),z["loads"].count(4)]
            values += [z[k] for k in ("seeks","backward","back_words","read_calls","read_words","meta_reads","stack","peak","insn")]
            print("\t".join(map(str,values)))
    print("Completed workloads",len(old),len(new))
if __name__=="__main__":
    main()
