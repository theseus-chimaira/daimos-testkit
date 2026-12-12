import pathlib,sys,csv,subprocess,re,hashlib,struct,os,collections,importlib.util
w,v78,v76,p,v73=map(pathlib.Path,sys.argv[1:]);s=importlib.util.spec_from_file_location('selector',p.parent/'p10super-p10fold-20261211-v37/select-v37.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m);exe=w/'bin/p10objopt';env=dict(os.environ,P10FOLD_RESEARCH_GROUPS_V36='1');prefix=pathlib.Path(os.environ['PDP10_PREFIX'])/'bin'
with (p/'data/current-v79.tsv').open('w') as f:
 o=csv.writer(f,delimiter='\t',lineterminator='\n');o.writerow(['domain','min','greedy_words','python_words','c_words','nodes','greedy_image','exact_image','bss','status'])
 for x in sorted((v78/'corpus').glob('*.list')):
  paths=x.read_text().splitlines();d=w/x.stem;d.mkdir();
  for n in (1,2):
   g=d/f'{n}.greedy';e=d/f'{n}.exact';a=subprocess.run([str(exe),'fold','-m',str(n),'-P',str(g),*paths],env=env,capture_output=True,text=True,check=True);b=subprocess.run([str(exe),'fold','--exact','-m',str(n),'-P',str(e),*paths],env=env,capture_output=True,text=True,check=True);assert a.stderr==b.stderr;groups=collections.defaultdict(list)
   for l in a.stderr.splitlines():
    k,nw,i,off,r=map(int,l.split('\t'));groups[k].append(((i,off,nw),bool(r)))
   gain,rules,_,done,_=m.select(list(groups.values()),1000000);assert done
   savings=lambda p:sum(int(l.split('\t')[-1],8) for l in p.read_text().splitlines()[1:]);greedy=savings(g);exact=savings(e);assert gain==exact;nodes=int(re.search(r'EXACT ZERO-COST TOTAL: .*; (\d+) NODES',b.stdout)[1]);images=[];bss=[]
   if x.stem in ('dsh-v73','darc','dlink','objdump'):
    for plan in (g,e):
     dxr=plan.with_suffix(plan.suffix+'.dxr');mp=dxr.with_suffix('.map');subprocess.run([str(v76/'dlink-v76b'),'--strip-unused','--daimos-uuo-relax','-b','020','--fold-plan',str(plan),'-o',str(dxr),'-M',str(mp),*paths],check=True,capture_output=True);subprocess.run([str(prefix/'dxrcheck'),str(dxr)],check=True,capture_output=True);_,h,_=struct.unpack('<3Q',dxr.read_bytes()[:24]);images.append(h>>18);bss.append(h&0o777777)
    assert bss[0]==bss[1];assert images[1]<=images[0];
    if x.stem=='dsh-v73':
     sy={k:int(v,8) for k,v in (l.split() for l in e.with_suffix('.exact.map').read_text().splitlines())};assert sy['dsh_receive_end_v313']==sy['dsh_login_begin_v314'] and sy['dsh_login_end_v314']==sy['dsh_init_begin_v305'] and sy['dsh_init_end_v305']==sy['dsh_heap_reserve_v276']==16+images[1]
     if n==1:assert images[1]==10277 and bss[1]==933
   else:images=['',''];bss=['']
   row=[x.stem,n,greedy,gain,exact,nodes,*images,bss[0],'PASS'];o.writerow(row);f.flush();print(*row,flush=True)
