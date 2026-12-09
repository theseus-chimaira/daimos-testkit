#!/usr/bin/env python3
"""Read-only, conservative DOBJ relocation census for a monolithic DSH.
Consumes objdump output and byte-identical DAS marker assemblies.
Not a linker garbage collector or instruction-level proof.
"""
import bisect
import collections
import pathlib
import re
import shlex
import struct
import sys

b,w=map(pathlib.Path,sys.argv[1:])
inputs=[pathlib.Path(x) for x in shlex.split(next(l for l in
    (b/'build.log').read_text().splitlines() if l.startswith('dlink ')))
    if x.endswith('.dobj')]
defs={}
sizes={}
rel=[]
regions={}
names={}
roots=set()
for f in inputs:
    k=f.stem
    t=(w/(k+'.dump')).read_text()
    h=list(map(int,re.search(
        r'text=(\d+) data=(\d+) bss=(\d+) symbols=(\d+) relocs=(\d+)',t).groups()))
    sizes[k]=dict(zip(('.text','.data','.bss'),h[:3]))
    ss=re.findall(r'^\s*\d+ (DEF|UNDEF)\s+(\S+)\s+([0-7]+),,([0-7]+) (\S+)$',t,re.M)
    assert len(ss)==h[3],(k,len(ss),h[3])
    for kind,sec,lh,rh,n in ss:
        if kind!='DEF':continue
        assert lh=='000000'
        assert n not in defs
        defs[n]=(k,sec,int(rh,8))
    rr=re.findall(r'^(\.\w+)\+([0-7]+) type=(\d+) (target|symbol)=(\S+) addend=([0-7]+),,([0-7]+)$',t,re.M)
    assert len(rr)==h[4],(k,len(rr),h[4])
    for sec,off,kind,typ,dst,lh,rh in rr:
        add=int(rh,8)
        if lh=='777777':add-=1<<18
        else:assert lh=='000000'
        rel.append((k,sec,int(off,8),int(kind),typ,dst,add))
    # Without a label map, retain the whole object as a single range.
    cuts={0:['<start>']}
    lab=w/(k+'.marked.labels')
    if lab.exists():
        ls={x.split()[0]:int(x.split()[1],8)
            for x in lab.read_text().splitlines()}
        section='.text'
        textnames=set()
        for line in (w/(k+'.marked.s')).read_text().splitlines():
            m=re.match(r'^\s*\.(text|data|bss)\s*$',line)
            if m:section='.'+m[1]
            m=re.match(r'^([\w%.$-]+):',line)
            if m and section=='.text':textnames.add(m[1])
        end=ls['reach_text_end_v222']
        assert end<=h[0]
        for n,a in ls.items():
            if n not in textnames or n.startswith(('%','.')) or a>=end:continue
            cuts.setdefault(a,[]).append(n)
        if end<h[0]:cuts.setdefault(end,[]).append('<literal-pool>')
    for sec,sz in sizes[k].items():
        if not sz:continue
        starts=sorted(cuts) if sec=='.text' else [0]
        regions[k,sec]=starts
        for a,z in zip(starts,starts[1:]+[sz]):
            ns=cuts[a] if sec=='.text' else [sec]
            names[k,sec,a]=(z-a,'/'.join(n for n in ns if n!='<start>') or '<start>')
            # Keep all data/BSS and literal pools conservatively.
            if sec!='.text' or '<literal-pool>' in ns:roots.add((k,sec,a))

def node(k,s,a):
    assert (k,s) in regions,(k,s,a)
    assert 0<=a<sizes[k][s],(k,s,a,sizes[k][s])
    q=regions[k,s]
    return k,s,q[bisect.bisect_right(q,a)-1]

graph=collections.defaultdict(set)
edges=collections.Counter()
outside=[]
for k,sec,off,kind,typ,dst,add in rel:
    src=node(k,sec,off)
    if typ=='symbol':
        assert dst in defs,dst
        tk,ts,base=defs[dst]
        a=base+add
    else:tk,ts,a=k,dst,add
    if ts=='ABS':continue
    edges[k,tk]+=1
    if not 0<=a<sizes[tk][ts]:
        outside.append((k,sec,off,tk,ts,a))
        roots.update(n for n in names if n[0]==tk and n[1]==ts)
        continue
    graph[src].add(node(tk,ts,a))
roots.add(node(*defs['_start']))
# Retain fall-through and skip-over-next-instruction edges. Treat
# unknown UUOs/I/O, XCT, PUSHJ (possible skip return), and all test
# families conservatively. Do not decode inline data as proof of
# reachability or as grounds for deleting instructions.
def may_skip(word):
    op=word>>27
    return (op<0o200 or op>=0o700 or
        op in (0o256,0o260) or 0o300<=op<=0o317 or
        0o330<=op<=0o337 or 0o350<=op<=0o357 or
        0o370<=op<=0o377 or 0o600<=op<=0o677)

for f in inputs:
    k=f.stem
    if not (w/(k+'.marked.labels')).exists():continue
    raw=f.read_bytes()
    for a in regions[k,'.text'][1:]:
        prev=struct.unpack_from('<Q',raw,8*(5+a-1))[0]
        op=prev>>27
        ac=(prev>>23)&15
        if not (op==0o263 or (op==0o254 and ac==0)):
            graph[node(k,'.text',a-1)].add(node(k,'.text',a))
        if a>=2:
            before=struct.unpack_from('<Q',raw,8*(5+a-2))[0]
            if may_skip(before):
                graph[node(k,'.text',a-2)].add(node(k,'.text',a))

seen=set(roots)
todo=list(roots)
while todo:
    n=todo.pop()
    for x in graph[n]-seen:
        seen.add(x)
        todo.append(x)
print('Objects',len(inputs),'relocations',len(rel),'definitions',len(defs),
      'regions',len(names),'roots',len(roots),'unresolved',0,'outside',outside)
print('Reloc types',dict(collections.Counter(r[3] for r in rel)))
print('Total words',{s:sum(x[s] for x in sizes.values())
    for s in ('.text','.data','.bss')})
print('Per object TEXT regions reachable/total, unreachable words:')
for k in sizes:
    ns=[n for n in names if n[0]==k and n[1]=='.text']
    dead=[n for n in ns if n not in seen]
    print(k,len(ns)-len(dead),len(ns),sum(names[n][0] for n in dead))
    for n in dead:print(' CANDIDATE',oct(n[2]),names[n])
print('All nonreachable',[(n,names[n]) for n in names if n not in seen])
print('External symbols no symbolic relocation reference:',
    sorted(set(defs)-{r[5] for r in rel if r[4]=='symbol'}))
objseen={'crt0'}
while True:
    new=objseen|{b for a,b in edges if a in objseen}
    if new==objseen:break
    objseen=new
print('Object closure',len(objseen),'of',len(inputs),'missing',set(sizes)-objseen)

# Stronger reference census: no artificial data/literal roots.
start=node(*defs['_start'])
closure={start}
todo=[start]
while todo:
    n=todo.pop()
    for x in graph[n]-closure:
        closure.add(x)
        todo.append(x)
print('Entry-only grouped closure',len(closure),'of',len(names))
print('Outside entry-only closure:',[(n,names[n]) for n in names
    if n not in closure])
# Count actual address references, not just external symbol names.
# Multiple entry symbols can denote the same machine word.
targets=collections.Counter()
for k,sec,off,kind,typ,dst,add in rel:
    if typ=='symbol':
        tk,ts,base=defs[dst]
        dest=(tk,ts,base+add)
    else:dest=(k,dst,add)
    if node(k,sec,off) in closure:targets[dest]+=1
print('Distinct public TEXT addresses:',
    len({v for v in defs.values() if v[1]=='.text'}))
print('Public TEXT addresses without exact incoming relocation:',
    [(n,v) for n,v in defs.items() if v[1]=='.text' and not targets[v]])
print('Aliases sharing an address:',
    [(v,[n for n,x in defs.items() if x==v]) for v in sorted(set(defs.values()))
    if sum(x==v for x in defs.values())>1])
