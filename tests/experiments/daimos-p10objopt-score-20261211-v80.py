#!/usr/bin/env python3
"""Check shared scoring and unchanged group admission against V79/V67."""
import collections,csv,pathlib,subprocess,sys,os
w,old,v78,p=map(pathlib.Path,sys.argv[1:]);exe=w/'bin/p10objopt';legacy=old/'bin/p10objopt';env=dict(os.environ,P10FOLD_RESEARCH_GROUPS_V36='1');dest=w/'regression';dest.mkdir()
with (p/'data/legacy-v80.tsv').open('w') as f:
 o=csv.writer(f,delimiter='\t',lineterminator='\n');o.writerow(['domain','mode','status'])
 for x in sorted((v78/'corpus').glob('*.list')):
  paths=x.read_text().splitlines();plan=dest/'current.fold'
  for mode in ('fold','exact','analyze'):
   args=['fold' if mode!='analyze' else mode,'-m','1','-P',str(plan),*paths]
   if mode!='fold':args.insert(1,'--exact')
   a=subprocess.run([str(legacy),*args],env=env,capture_output=True,check=True);before=plan.read_bytes();b=subprocess.run([str(exe),*args],env=env,capture_output=True,check=True);assert (a.stdout,a.stderr,before)==(b.stdout,b.stderr,plan.read_bytes()),(x,mode);o.writerow([x.stem,mode,'PASS']);f.flush()
  print(x.stem,'legacy/combined exact PASS',flush=True)
# Score rejects malformed manifests and over-budget alternative counts.
object_path=(v78/'corpus/dsh-v73.list').read_text().splitlines()[0]
for i,contents in enumerate(('', '\n', object_path+'\t\n', '\t'+object_path+'\n', str(dest/'missing.dobj')+'\n', (object_path+'\t'+object_path+'\n')*20)):
 manifest=dest/f'bad-{i}.tsv';manifest.write_text(contents);l=dest/f'bad-{i}.list';q=dest/f'bad-{i}.fold';r=subprocess.run([str(exe),'score','-L',str(l),'-P',str(q),str(manifest)],capture_output=True);assert r.returncode and not l.exists() and not q.exists(),(i,r.returncode)
# A fixed one-slot domain is also a legal score input.
manifest=dest/'single.tsv';manifest.write_text(object_path+'\n');l=dest/'single.list';q=dest/'single.fold';r=subprocess.run([str(exe),'score','-L',str(l),'-P',str(q),str(manifest)],check=True,capture_output=True,text=True);assert l.read_text()==object_path+'\n';assert q.read_text().startswith('P10FOLD1\n');assert len(r.stdout.splitlines())==2
print('six invalid manifest/budget cases and fixed single slot PASS',flush=True)
