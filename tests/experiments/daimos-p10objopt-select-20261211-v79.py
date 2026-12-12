#!/usr/bin/env python3
"""Exhaustive small cases and archived V37 corpus against C exact selection."""
import collections,csv,importlib.util,itertools,pathlib,random,subprocess,sys,time
src,driver,corpus,out=map(pathlib.Path,sys.argv[1:]);old=src.parent.parent/'p10super-p10fold-20261211-v37/select-v37.py';spec=importlib.util.spec_from_file_location('v37',old);v37=importlib.util.module_from_spec(spec);spec.loader.exec_module(v37)
proc=subprocess.Popen([str(driver)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
def overlap(a,b):return a[0]==b[0] and max(a[1],b[1])<min(a[1]+a[2],b[1]+b[2])
def run(groups,limit=1000000):
    p=proc.stdin;p.write(f'{len(groups)} {limit}\n')
    for g in groups:
        p.write(f'{g[0][0][2]} {len(g)}\n');p.writelines(f'{a[0]} {a[1]} {int(r)}\n' for a,r in g)
    p.flush();rc,score,nodes,n=map(int,proc.stdout.readline().split());rules=[]
    for _ in range(n):
        a,b,c,d,e=map(int,proc.stdout.readline().split());rules.append(((a,b,e),(c,d,e)))
    choices=collections.defaultdict(set)
    for g in groups:
        for a,r in g:
            if r:choices[a].update(b for b,_ in g if not overlap(a,b))
    if rc:assert not rules and score==0;return rc,score,nodes,rules
    assert sum(a[2] for a,b in rules)==score
    assert not any(overlap(a,b) for a,b in itertools.combinations([a for a,_ in rules],2))
    assert all(b in choices[a] and not any(overlap(b,d) for d,_ in rules) for a,b in rules)
    return rc,score,nodes,rules
def check(g):
    choices={}
    for group in g:
        for a,r in group:
            if r:choices.setdefault(a,set()).update(b for b,_ in group if not overlap(a,b))
    best=0
    for n in range(len(choices)+1):
        for ds in itertools.combinations(choices,n):
            if any(overlap(a,b) for a,b in itertools.combinations(ds,2)):continue
            if all(any(not any(overlap(b,d) for d in ds) for b in choices[a]) for a in ds):best=max(best,sum(a[2] for a in ds))
    rc,score,_,_=run(g);assert rc==0 and score==best,(g,score,best)
check([]);check([[((0,0,2),1),((1,0,2),0)],[((2,0,2),1),((1,1,2),0)]]);check([[((0,0,2),1),((1,0,2),1)],[((0,1,3),1),((2,0,3),0)]])
rng=random.Random(79)
for _ in range(2000):
    g=[]
    for _ in range(rng.randrange(1,5)):
        n=rng.randrange(1,4);g.append(list({(rng.randrange(3),rng.randrange(5),n):rng.randrange(2) for _ in range(rng.randrange(2,5))}.items()))
    check(g)
assert run([[((0,0,2),1),((1,0,2),0)]],0)[0]==1
assert run([[((0,0,2),1),((1,0,2),0)]],1)[0]==1
print('2003 exhaustive comparisons and 2 search-limit checks PASS',flush=True)
with out.open('w') as f:
    o=csv.writer(f,delimiter='\t',lineterminator='\n');o.writerow(['case','python_words','c_words','c_nodes','python_seconds','c_seconds','rules'])
    for x in sorted(corpus.glob('*.groups')):
        g=collections.defaultdict(list)
        for l in x.read_text().splitlines():
            k,n,i,a,r=map(int,l.split('\t'));g[k].append(((i,a,n),bool(r)))
        start=time.monotonic();want,_,_,done,_=v37.select(list(g.values()),1000000);t=time.monotonic()-start;assert done
        start=time.monotonic();rc,got,nodes,rules=run(list(g.values()));u=time.monotonic()-start;assert rc==0 and want==got,(x,want,got,rc)
        o.writerow([x.stem,want,got,nodes,t,u,len(rules)]);f.flush()
proc.stdin.close();assert proc.wait()==0
print('historical corpus comparisons PASS',flush=True)
