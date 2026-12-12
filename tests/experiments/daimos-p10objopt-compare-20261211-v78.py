#!/usr/bin/env python3
"""Compare modular and unified paths without changing inputs or policy."""
import csv,pathlib,subprocess,sys,hashlib,time
w,oldfold,oldsuper,out=map(pathlib.Path,sys.argv[1:]);new=w/'p10objopt-v78'
def run(args):
    start=time.monotonic();r=subprocess.run(list(map(str,args)),stdout=subprocess.PIPE,stderr=subprocess.PIPE,check=True);return r.stdout,r.stderr,time.monotonic()-start
with out.open('w') as f:
    o=csv.writer(f,delimiter='\t',lineterminator='\n');o.writerow(['domain','objects','mode','old_seconds','new_seconds','stdout_sha256','stderr_sha256','status'])
    for x in sorted((w/'corpus').glob('*.list')):
        d=w/x.stem;d.mkdir();paths=x.read_text().splitlines();reports={}
        for mode,opts in [('super',[]),('peephole',['--peephole-only']),('guarded',['--guarded-plan']),('branch',['--branch-report'])]:
            a,b,t=run([oldsuper,*opts,*paths]);c,e,u=run([new,'super',*opts,*paths]);assert (a,b)==(c,e),(x,mode);reports[mode]=(a,b);o.writerow([x.stem,len(paths),mode,t,u,hashlib.sha256(a).hexdigest(),hashlib.sha256(b).hexdigest(),'PASS']);f.flush()
        for m in (1,2):
            plan=d/'plan.fold';args=['-m',m,'-P',plan,*paths];a,b,t=run([oldfold,*args]);before=plan.read_bytes();c,e,u=run([new,'fold',*args]);assert (a,b,before)==(c,e,plan.read_bytes()),(x,m);o.writerow([x.stem,len(paths),f'fold-{m}',t,u,hashlib.sha256(a).hexdigest(),hashlib.sha256(b).hexdigest(),'PASS']);f.flush()
            if m==1:
                c,e,u=run([new,'analyze',*args]);assert (c,e,plan.read_bytes())==(reports['super'][0]+a,reports['super'][1]+b,before),(x,'combined');o.writerow([x.stem,len(paths),'combined',0,u,hashlib.sha256(c).hexdigest(),hashlib.sha256(e).hexdigest(),'PASS']);f.flush()
        print(x.stem,'PASS',flush=True)
