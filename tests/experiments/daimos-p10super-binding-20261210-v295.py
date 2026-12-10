#!/usr/bin/env python3
"""Bind existing minimal DSH objects to their actual assembler source.

Research input preparation, not a transformation or equivalence verifier.
Usage: script DAIMOS_TREE USERLAND_BUILD NEW_WORK_DIR [tail]
"""
import os
from pathlib import Path
import re
import subprocess
import sys

src,build,w=(Path(s).resolve() for s in sys.argv[1:4]);w.mkdir()
tail=len(sys.argv)>4 and sys.argv[4]=='tail'
assert len(sys.argv)==4 or (len(sys.argv)==5 and tail)
os.environ['PATH']=str(Path(os.environ['PDP10_PREFIX'])/'bin')+':'+os.environ['PATH']
link=subprocess.check_output(['make','-s','-C',str(src/'userland'),'COMPILER=gcc','DSH_PROFILE=minimal','USERLAND_BUILD='+str(build),'--eval=v292-list: ; @printf "%s\\n" $(DSH_S_OBJS) $(DSH_C_OBJS)','v292-list'],text=True)
(w/'dsh-link-order').write_text(link)
markers=w/'marked';markers.mkdir();bound=w/'source-bound';bound.mkdir()
ops='move|movei|movsi|setz|seto|hrrz|hlrz|hllz|hrlz|andi|iori|xori|eqvi'
if tail:ops+='|jrst|popj'
pat=re.compile(r'^\s*('+ops+r')\s+',re.I)
narrow=pat
rows=[];mrows=[]
for line in link.splitlines():
    p=Path(line);a=p.with_suffix('.s');generated=a.exists()
    if not generated:
        a=(src/'userland'/p.relative_to(build/'dsh')).with_suffix('.s')
        if p.name=='syscall.dobj':a=p.with_name('syscall-selected-v1.s')
    q=bound/(p.stem+'.dobj');subprocess.run(['das','-F','-C','-O',str(q),str(a)],check=True)
    assert q.read_bytes()==p.read_bytes(),p
    origin='generated-header' if generated else 'native-or-mixed'
    rows.append(('dsh',str(p),str(a),origin,'exact'))
    if not generated:continue
    lines=a.read_text().splitlines(keepends=True)
    base=markers/('dsh-'+p.stem);q=base.with_suffix('.s');o=base.with_suffix('.dobj');lab=base.with_suffix('.labels')
    def run(ii):
        ii=set(ii)
        q.write_text(''.join(('p10audit_v292_l%06d:\n'%i if i in ii else '')+l for i,l in enumerate(lines,1)))
        r=subprocess.run(['das','-F','-C','-L',str(lab),'-O',str(o),str(q)],capture_output=True)
        return r.returncode==0 and o.read_bytes()==p.read_bytes()
    ii=[i for i,l in enumerate(lines,1) if pat.match(l)]
    if not run(ii):
        print('full marker binding changes assembly:',p.name)
        ii=[i for i,l in enumerate(lines,1) if narrow.match(l)]
        if not run(ii):
            good=[]
            for i in ii:
                if run(good+[i]):good.append(i)
            ii=good
            assert run(ii),p
    mrows.append(('dsh',str(p),str(a),origin,str(lab),str(len(ii))))
(w/'source-binding.tsv').write_text(''.join('\t'.join(x)+'\n' for x in rows))
(w/'marker-binding.tsv').write_text(''.join('\t'.join(x)+'\n' for x in mrows))
print('exact objects',len(rows),'generated sources',len(mrows))
