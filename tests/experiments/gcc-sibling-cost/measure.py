#!/usr/bin/env python3
"""Compare independently linked sibling-call shapes against a control.

Use the existing Type 166 profiler parser; measure whole resident images,
not assembly-line estimates. Both variants use the same assembler, CRT,
abort support and libraries. Keep independent SIMH and AAP evidence.
"""
import argparse
import concurrent.futures
import json
import os
from pathlib import Path
import re
import runpy
import subprocess
import tempfile

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--control', type=Path, required=True)
p.add_argument('--candidate', type=Path, required=True)
p.add_argument('--assembler', type=Path, required=True)
p.add_argument('--crt', type=Path, required=True)
p.add_argument('--abort', type=Path, required=True)
p.add_argument('--testkit', type=Path, required=True)
p.add_argument('--prefix', type=Path, default=Path(os.environ['PDP10_PREFIX']))
p.add_argument('--guard-only', action='store_true')
p.add_argument('--hosted-split', action='store_true',
               help='Replay the split-wide fixture with built-ins enabled')
a=p.parse_args()
source=Path(__file__).resolve().with_name('witness.c')
V=runpy.run_path(str(a.testkit/'tools/measure-gcc-pdp6-phase-h-v588.py'))
b=a.prefix/'bin'; lib=a.prefix/'lib/gcc-lib/pdp10-dec-none/3.2'
env=dict(os.environ,TMPDIR=os.environ.get('TMPDIR') or str(Path.home()/'tmp'))
for k in ('GCC_EXEC_PREFIX','COMPILER_PATH','LIBRARY_PATH','CPATH','C_INCLUDE_PATH','P10PERF_AAP_V1','P10PERF_AAP_V2','P10PERF_AAP_V3','P10_AAP_INTERLEAVE_V1'):
    env.pop(k,None)
w=Path(tempfile.mkdtemp(prefix='gcc-sibling-cost-',dir=env['TMPDIR']))
print('Evidence:',w,flush=True)

def run(cmd, log, **kw):
    with log.open('wb') as out:
        subprocess.run([str(x) for x in cmd],stdout=out,stderr=subprocess.STDOUT,
                       check=True,timeout=60,env=kw.get('env',env),cwd=log.parent)

def task(job):
    label,cc,arch,bits,case=job
    d=w/f'{label}-{arch}-{bits}-{case}'; d.mkdir()
    asm=d/'guest.s'; obj=d/'guest.dobj'; image=d/'guest.dxr'; mp=d/'guest.map'
    flags=['-DCASE='+str(case)] if isinstance(case,int) else []
    src=(source if flags else source.with_name('guard.c') if case=='guard'
         else a.testkit/'tests/semantic/regression/gcc-split-sibcall-v60u.c')
    raw='raw72/' if bits==72 else ''
    run([b/'pdp10-dec-none-gcc','-B'+str(cc.resolve().parent)+'/', '-Os','-march='+arch,
         '-mlong-long-%dbit'%bits,
         *([] if a.hosted_split else ['-std=c99','-fno-builtin','-fno-common','-ffreestanding']),
         *flags,'-da','-S',src,'-o',asm],d/'compile.log')
    run([a.assembler,'-B','-C','-o',obj,asm],d/'assemble.log')
    run([b/'dlink','--integer-abi=%d'%bits,'-b','1000','-o',image,'-M',mp,
         a.crt,obj,a.abort,lib/(raw+'freestanding/libp10c-v2.a'),
         lib/(('pdp6/' if arch=='pdp6' else '')+raw+'libgcc.a')],d/'link.log')
    addr={name:int(value,8) for name,value in (line.split() for line in mp.read_text().splitlines() if len(line.split())==2)}
    addresses=[addr[n] for n in ('__test_exit','fail_id')]
    req=d/'request.txt';req.write_text('P10RUN_BATCH_V1\n%s\n1000\n1000\n1000000\n%s\n'%(image,'\n'.join('%o'%x for x in addresses)))
    run([b/'pdp6-aap-batch-v1',req],d/'aap-profile.log',env=dict(env,P10PERF_AAP_V3='1'))
    log=(d/'aap-profile.log').read_text();steps=int(re.search(r'^P10RUN_STOP_V1 HALT 000000 (\d+)$',log,re.M)[1]);r=V['parse_profile'](log,steps,addresses)
    im=d/'guest.simh';ini=d/'guest.ini'
    run([b/'dxrconvert','--simh','-b','1000','--no-go',image,im],d/'convert.log')
    ini.write_text('do %s\nbreak 20\ndeposit PC 1000\nstep 1000000\n'%im+''.join('echo CHECK %s\nexamine %o\n'%(n,addr[n]) for n in ('__test_exit','fail_id'))+'quit\n')
    run([b/'pdp6',ini],d/'simh.log')
    sim=(d/'simh.log').read_text()
    for name in ('__test_exit','fail_id'):
        assert re.search(r'CHECK '+name+r'\s+0*%o:\s+0{12}\b'%addr[name],sim),sim[-1500:]
    z=image.read_bytes();word=lambda i:int.from_bytes(z[i*8:i*8+8],'little');total,bss=word(1)>>18,word(1)&0o777777
    text=asm.read_text();fwd=re.search(r'^forward:\n(.*?)(?=^\w[\w%]*:|\Z)',text,re.M|re.S)
    tail=bool(re.search(r'^\s*jrst\s+sink\s*$',fwd[1],re.M)) if fwd else None
    return dict(variant=label,arch=arch,bits=bits,case=case,words=total+bss,ticks=r['ticks'],stack=r['stack_peak'],tail=tail,steps=steps,object_sha256=V['sha'](obj))

jobs=[(label,cc,arch,bits,case) for label,cc in [('control',a.control),('candidate',a.candidate)] for arch in ('base','pdp6') for bits in (71,72) for case in (('guard',) if a.guard_only else ('split',) if a.hosted_split else (*range(8),'split'))]
rows=[]
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    for fut in concurrent.futures.as_completed([pool.submit(task,j) for j in jobs]):
        r=fut.result();rows.append(r);print(json.dumps(r),flush=True)
(w/'report.json').write_text(json.dumps(rows,indent=2)+'\n')
