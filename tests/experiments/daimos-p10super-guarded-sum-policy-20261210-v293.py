#!/usr/bin/env python3
"""Regression fixture using the existing PDP6 guest console and JFCL policy.

Test two exact heap guard shapes against an indexed MOVEI replacement.
This is not a generic legality checker or an optimizer. Test the arithmetic
flags using existing JFCL semantics (V210), not the PC-change flag.
"""
from pathlib import Path
import os,re,struct,subprocess,sys
sys.path.insert(0,str(Path(os.environ['PDP10_TESTKIT'])/'tools'))
from aap_guest_console_v1 import run_guest
W=Path(sys.argv[1]);W.mkdir();H=(1<<18)-1;M=(1<<36)-1

def ins(op,ac=0,ea=0,x=0):
    return op<<27|ac<<23|x<<18|(ea&H)

# Bind exact source-derived DOBJ words and entry offsets.
raw=Path(sys.argv[2]).read_bytes();n=struct.unpack_from('<Q',raw,8)[0]>>18;t=struct.unpack_from('<%dQ'%n,raw,40)
assert t[0o4:0o6]==(ins(0o301,1,1),ins(0o301,1,H-1))
assert t[0o7:0o11]==(ins(0o200,0o12,1),ins(0o271,0o12,1))
assert t[0o104:0o106]==(ins(0o301,2,0),ins(0o301,2,H-1))
assert t[0o107:0o111]==(ins(0o200,0o13,1),ins(0o275,0o13,1))
assert t[0o111:0o113]==(ins(0o200,0o12,2),ins(0o271,0o12,1))
# The exact second guard also rejects zero before the two CAILs.
values=(0,1,2,H-3,H-2,H-1,H,H+1,1<<18,1<<35,(1<<35)-1,M-1,M)
seeds=(0,M,(1<<35)-1)
words={};results=[];ranges=[];pc=0o1000;data=0o20000

def emit(v):
    global pc
    a=pc;words[a]=v;pc+=1;return a

def literal(v):
    global data
    a=data;words[a]=v&M;data+=1;return a

for shape in ('alloc','grow'):
    ac=1 if shape=='alloc' else 2
    for value in values:
        for seed in seeds:
            pair=[];start=pc;dstart=data
            for replacement in (False,True):
                # Clear selected flags, then seed normal/carry/overflow
                # context with ADDI. All other setup uses pure moves.
                emit(ins(0o255,0o17,pc+1));emit(ins(0o200,6,literal(seed)));emit(ins(0o271,6,1))
                emit(ins(0o200,ac,literal(value)));emit(ins(0o474,0o12));emit(ins(0o201,5,0));emit(ins(0o474,0o13))
                if shape=='grow':emit(ins(0o200,1,literal(seed)))
                zero=None
                if shape=='grow':zero=emit(0)
                emit(ins(0o301,ac,1 if shape=='alloc' else 0));emit(ins(0o301,ac,H-1));branch=emit(0)
                if shape=='grow':emit(ins(0o200,0o13,1));emit(ins(0o275,0o13,1))
                if replacement:emit(ins(0o201,0o12,1,ac))
                else:emit(ins(0o200,0o12,ac));emit(ins(0o271,0o12,1))
                # Branch target is the same semantic continuation.
                words[branch]=ins(0o254,0,pc)
                if zero is not None:words[zero]=ins(0o322,ac,pc)
                for bit in (0o10,0o4,0o2):
                    emit(ins(0o255,bit,pc+2));emit(ins(0o254,0,pc+2));emit(ins(0o435,5,bit))
                dst=literal(0);flags=literal(0);src=literal(0);tmp=literal(0)
                emit(ins(0o202,0o12,dst));emit(ins(0o202,5,flags));emit(ins(0o202,ac,src));emit(ins(0o202,0o13,tmp));pair.append((dst,flags,src,tmp))
            results.append((shape,value,seed,pair));ranges.append((start,pc,dstart,data))
emit(ins(0o254,4));assert pc<0o20000
addresses=[a for _,_,_,pair in results for result in pair for a in result]
(W/'init.ini').write_text('mkdev apr apr166\nmkdev ptr ptr760\nmkdev fmem fmem162 0\nmkdev mem0 moby mem_0\nconnectmem fmem 0 apr -1\nconnectmem mem0 0 apr 0\n')
cmds=['deposit %o %012o'%(a,v) for a,v in sorted(words.items())]+['go 1000']+['examine %o'%a for a in addresses]+['quit']
(W/'simh.ini').write_text('\n'.join(cmds)+'\n')
r=subprocess.run([os.environ['SIMH_PDP6'],str(W/'simh.ini')],capture_output=True,text=True,timeout=25);(W/'simh.log').write_text(r.stdout+r.stderr);assert r.returncode==0
read={int(a,8):int(v,8) for a,v in re.findall(r'(?m)^\s*([0-7]+):\s+([0-7]{12})\s*$',r.stdout)}
assert len(read)==len(addresses),(len(read),len(addresses))
for shape,value,seed,pair in results:
    a,b=([read[i] for i in r] for r in pair)
    expected=value+1 if 1<=value<=H-2 else M
    expected_tmp=(seed-1)&M if shape=='grow' and 1<=value<=H-2 else M
    assert a==b and a[0]==expected and a[2]==value and a[3]==expected_tmp,(shape,value,seed,a,b,expected)
assert len({read[pair[0][1]] for _,_,_,pair in results})>=3
print('SIMH matched',len(results),'guarded sequence pairs; result, arithmetic flags, preserved input')

# Reuse the AAP guest HALT acknowledgement with bounded batches.
read_aap={}
for first in range(0,len(results),3):
    end=min(first+3,len(results))
    start=ranges[first][0];stop=ranges[end-1][1]
    dstart=ranges[first][2];dstop=ranges[end-1][3]
    batch={a:words[a] for a in range(start,stop)}
    batch[stop]=ins(0o254,4)
    batch.update({a:words[a] for a in range(dstart,dstop)})
    reads=[a for _,_,_,pair in results[first:end] for r in pair for a in r]
    out,trace,states=run_guest(Path(os.environ['AAP_PDP6']),W,batch,reads,trace_enabled=False,start_address=start)
    (W/('aap-%03d.log'%first)).write_text(out+'\n'+trace)
    assert states[-1]=='HALTED'
    got={int(a,8):int(v,8) for a,v in re.findall(r'(?m)^.*?([0-7]{6}):\s+([0-7]{12})\s*$',out)}
    assert set(got)==set(reads),(first,got,reads)
    read_aap.update(got)
for shape,value,seed,pair in results:
    a,b=([read_aap[i] for i in r] for r in pair)
    expected=value+1 if 1<=value<=H-2 else M
    expected_tmp=(seed-1)&M if shape=='grow' and 1<=value<=H-2 else M
    assert a==b and a[0]==expected and a[2]==value and a[3]==expected_tmp,(shape,value,seed,a,b,expected)
assert len({read_aap[pair[0][1]] for _,_,_,pair in results})>=3
print('AAP matched',len(results),'guarded sequence pairs; result, arithmetic flags, preserved input')
