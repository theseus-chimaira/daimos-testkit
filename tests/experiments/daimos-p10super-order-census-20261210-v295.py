#!/usr/bin/env python3
"""Research projections only: no linked code, no new verifier.
Reuse V292 object decoding and dependency ordering. Extend the candidate
inventory to direct halfword AC and immediate EA/logic operations.
"""
from pathlib import Path
import sys,struct,collections
from daimos_p10super_dobj_v295 import read_obj, HALF
w=Path(sys.argv[1]);domain=sys.argv[2];tail=len(sys.argv)>3 and sys.argv[3]=='tail'
assert domain in ('register','stack','read') and (len(sys.argv)==3 or (len(sys.argv)==4 and tail))
objs=[Path(p) for p in (w/'dsh-link-order').read_text().splitlines()];parsed={p:read_obj(p) for p in objs};defs=collections.defaultdict(list)
for p,(_,_,_,_,ss,_) in parsed.items():
 for name,kind,sec,val in ss:
  if kind==1 and sec==1:defs[name].append((p,val&HALF))
for p,(_,_,_,_,ss,rr) in parsed.items():
 for loc,typ,target,off,s,add in rr:
  if typ in (2,4):
   assert 0<s<=len(ss)
   for q,v in defs[ss[s-1][0]]:parsed[q][2].add((v+add)&HALF)
OPS={0o200:'move',0o201:'movei',0o205:'movsi',0o400:'setz',0o474:'seto',0o550:'hrrz',0o554:'hlrz',0o510:'hllz',0o514:'hrlz',0o405:'andi',0o431:'xori',0o435:'iori',0o445:'eqvi'}
IMM={0o201,0o205,0o405,0o431,0o435,0o445};LOGIC={0o405,0o431,0o435,0o445};AC={0o200,0o550,0o554,0o510,0o514}
def decode(v,r):
 op,ac,ix,ea=v>>27,(v>>23)&15,(v>>18)&31,v&HALF
 if op not in OPS or ix&16 or not 1<=ac<=14:return None
 if op in AC:
  if not r and not ix and 1<=ea<=14:return ac,1<<ea,1<<ac
  if domain!='register' and ix==15 and not r:return ac,1<<15,1<<ac
  if domain=='read' and not ix and len(r)==1 and r[0][1] in (1,2):return ac,0,1<<ac
  return None
 if op in (0o400,0o474):
  if r or ix or ea:return None
  return ac,0,1<<ac
 if op not in IMM or ix==15:return None
 if r and (len(r)!=1 or r[0][1] not in (1,2)):return None
 return ac,((1<<ix) if ix else 0)|((1<<ac) if op in LOGIC else 0),1<<ac

def independent(x,y):
 _,xr,xw=x;_,yr,yw=y;return not (xw&(yr|yw) or yw&xr)

def order(vs,ds,keys,mode):
 pred=[{j for j in range(i) if not independent(ds[j],ds[i])} for i in range(len(ds))];done=[]
 key=lambda i:(ds[i][0],keys[i],i) if mode=='ac' else (-ds[i][0],keys[i],i) if mode=='reverse' else (keys[i],i)
 while len(done)<len(ds):
  i=min((i for i in range(len(ds)) if i not in done and pred[i]<=set(done)),key=key);done.append(i)
 return done

modes=('ac','reverse','opcode');proj={m:{} for m in modes};tot=collections.Counter();details=[]
for row in (w/'marker-binding.tsv').read_text().splitlines():
 kind,obj,asm,origin,label,count=row.split('\t');p=Path(obj)
 raw,words,entries,sites,ss,rr=parsed[p];entries=set(entries);lines=Path(asm).read_text().splitlines();markers={};rel=collections.defaultdict(list)
 for r in rr:
  if r[0]==1:rel[r[3]].append(r)
 for l in Path(label).read_text().splitlines():
  n,a=l.split()[:2];a=int(a,8)
  if n.startswith('p10audit_v292_l'):markers[a]=int(n.rsplit('l',1)[1])
  else:entries.add(a)
 valid={};keys={}
 for a,l in markers.items():
  if a>=len(words):continue
  q=decode(words[a],rel[a]);op=lines[l-1].strip().split()[0].lower()
  if q and OPS[words[a]>>27]==op:
   valid[a]=q;keys[a]=(words[a],tuple((r[1],r[2],ss[r[4]-1][0] if r[1]==2 else '',r[5]) for r in rel[a]))
 runs=[];run=[]
 for a in sorted(valid):
  if run and (a!=run[-1]+1 or a in entries or markers[a]!=markers[run[-1]]+1):runs.append(run);run=[]
  if not run and a and a-1 not in valid:
   # Explicitly bound ordinary JRST/POPJ cannot skip the first word.
   # This admits the start of the isolated tails p10fold can remove.
   if not tail:continue
   prev=words[a-1];op=prev>>27
   if a-1 not in markers or not ((op==0o254 and ((prev>>18)&511)==0 and lines[markers[a-1]-1].strip().lower().startswith('jrst ')) or (op==0o263 and ((prev>>18)&511)==(15<<5) and lines[markers[a-1]-1].strip().lower().startswith('popj '))):continue
  run.append(a)
 if run:runs.append(run)
 c=collections.Counter(valid=len(valid),relocated=sum(bool(rel[a]) for a in valid),indexed=sum(bool((words[a]>>18)&15) for a in valid),regions=sum(len(r)>1 for r in runs),region_words=sum(len(r) for r in runs if len(r)>1))
 for mode in modes:
  vs=words[:];move={}
  for run in runs:
   if len(run)<2:continue
   perm=order([words[i] for i in run],[valid[i] for i in run],[keys[i] for i in run],mode)
   if perm==list(range(len(run))):continue
   c[mode+'_changed']+=1;c[mode+'_moved']+=sum(i!=j for i,j in enumerate(perm));details.append((mode,p.name,oct(run[0]),str(len(run)),','.join(map(str,perm)),' ; '.join(lines[markers[i]-1].strip() for i in run)))
   for i,j in zip(run,perm):vs[i]=words[run[j]];move[run[j]]=i
  a=list(struct.unpack('<%dQ'%(len(raw)//8),raw));a[5:5+len(vs)]=vs;start=len(a)-3*len(rr)
  for i,r in enumerate(rr):
   if r[0]==1 and r[3] in move:a[start+3*i]=(a[start+3*i]&~HALF)|move[r[3]]
  proj[mode][p]=struct.pack('<%dQ'%len(a),*a)
 tot.update(c);print(p.name,dict(c))
print('TOTAL',dict(tot));(w/('order-v295-'+domain+'.tsv')).write_text(''.join('\t'.join(r)+'\n' for r in details))
for mode in ('base',*modes):
 out=w/('projection-'+domain+'-'+mode);out.mkdir();ls=[]
 for i,p in enumerate(objs):
  q=out/('%02d-'%i+p.name);q.write_bytes(proj.get(mode,{}).get(p,parsed[p][0]));ls.append(str(q))
 (out/'objects.list').write_text('\n'.join(ls)+'\n')
