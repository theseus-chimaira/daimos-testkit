#!/usr/bin/env python3
"""Research-only DOBJ projection for measuring possible fold opportunities.

Input: byte-identically rebound source/marker census from V292. No
assembler or application changes, no linked output or legality claim.
Restrict to direct, nonrelocated, explicitly marked register moves.
"""
from pathlib import Path
import collections
import re
import struct
import sys

w=Path(sys.argv[1]); HALF=(1<<18)-1
OPS={0o200:'MOVE',0o201:'MOVEI',0o205:'MOVSI',0o400:'SETZ',0o474:'SETO'}

def read_obj(path):
    raw=Path(path).read_bytes(); a=struct.unpack('<%dQ'%(len(raw)//8),raw)
    t,d=a[1]>>18,a[1]&HALF; ns,nr=a[2]&HALF,a[3]>>18
    pos=5+t+d; entries=set(); syms=[]; relocs=[]
    for i in range(ns):
        h,v=a[pos:pos+2]; pos+=2; length=(h>>18)&63
        chars=[]
        for n in a[pos:pos+(length+3)//4]:
            chars.extend((n>>27&127,n>>18&127,n>>9&127,n&127))
        name=bytes(chars[:length]).decode('ascii'); pos+=(length+3)//4
        kind,sec=(h>>33)&7,(h>>30)&7
        syms.append((name,kind,sec,v))
        if kind==1 and sec==1:entries.add(v&HALF)
    for i in range(nr):
        h,s,add=a[pos:pos+3];pos+=3
        relocs.append(((h>>33)&7,(h>>30)&7,(h>>27)&7,h&HALF,s&HALF,add))
    assert pos==len(a)
    reloc_sites={r[3] for r in relocs if r[0]==1}
    for loc,typ,target,off,s,add in relocs:
        if typ in (1,3) and target==1:entries.add(add&HALF)
    return raw,list(a[5:5+t]),entries,reloc_sites,syms,relocs

# Cross-object symbol+addend references are additional possible entries.
objs=[Path(p) for p in (w/'dsh-link-order').read_text().splitlines()]
parsed={p:read_obj(p) for p in objs}; defs=collections.defaultdict(list)
for p,(_,_,_,_,ss,_) in parsed.items():
    for name,kind,sec,val in ss:
        if kind==1 and sec==1:defs[name].append((p,val&HALF))
for p,(_,_,_,_,ss,rr) in parsed.items():
    for loc,typ,target,off,s,add in rr:
        if typ in (2,4):
            assert 0<s<=len(ss)
            n=ss[s-1][0]
            for q,v in defs[n]:parsed[q][2].add((v+add)&HALF)


def decode(v):
    op,ac,ix,ea=v>>27,(v>>23)&15,(v>>18)&31,v&HALF
    if op not in OPS or ix or not 1<=ac<=14:return None
    if op==0o200:
        if not 1<=ea<=14:return None
        return ac,1<<ea,1<<ac
    if op in (0o400,0o474) and ea:return None
    return ac,0,1<<ac


def independent(x,y):
    _,xr,xw=x;_,yr,yw=y
    return not (xw&(yr|yw) or yw&xr)


def order(vs,ds,mode):
    pred=[{j for j in range(i) if not independent(ds[j],ds[i])} for i in range(len(ds))]
    key=lambda i:(ds[i][0],vs[i],i) if mode=='ac' else (-ds[i][0],vs[i],i) if mode=='reverse' else (vs[i],i)
    done=[]
    while len(done)<len(ds):
        i=min((i for i in range(len(ds)) if i not in done and pred[i]<=set(done)),key=key)
        done.append(i)
    return [vs[i] for i in done],done

# Markers explicitly identify source instructions, not data in TEXT.
# Only adjacent source lines with no intervening label/directive and
# adjacent assembled offsets are considered. Split at every real label
# and relocation entry. A preceding known pure MOVE/constant assignment
# cannot skip the first word. Other predecessors are conservatively frozen.
rows=[]; shorten=[]; total=collections.Counter(); projections={m:{} for m in ('ac','reverse','opcode','zero','aczero','reversezero')}
for line in (w/'marker-binding.tsv').read_text().splitlines():
    kind,obj,asm,origin,label,count=line.split('\t');p=Path(obj)
    if kind!='dsh' or origin!='generated-header':continue
    raw,words,entries,sites,_,_=parsed[p]; entries=set(entries)
    lines=Path(asm).read_text().splitlines(); markers={}
    for l in Path(label).read_text().splitlines():
        n,a=l.split()[:2];a=int(a,8)
        if n.startswith('p10audit_v292_l'):markers[a]=int(n.rsplit('l',1)[1])
        else:entries.add(a)
    valid={}
    for a,l in markers.items():
        if a>=len(words) or a in sites:continue
        q=decode(words[a]);op=lines[l-1].strip().split()[0].lower()
        if q and OPS[words[a]>>27].lower()==op:valid[a]=q
    runs=[]; run=[]
    for a in sorted(valid):
        if run and (a!=run[-1]+1 or a in entries or markers[a]!=markers[run[-1]]+1):
            runs.append(run);run=[]
        if not run:
            # Require a known pure predecessor, or beginning of TEXT.
            # The predecessor itself is never part of a new run merely
            # because it has the same opcode: it must be source-bound.
            if a and a-1 not in valid:continue
        run.append(a)
    if run:runs.append(run)
    c=collections.Counter(valid=len(valid))
    # Research candidates only: MOVE writes just its destination and
    # cannot change arithmetic flags. An identity/dead write must be
    # a real instruction and never be a distinct entry or skip target.
    # Use the same deliberately narrow single-entry runs as above.
    for rr in runs:
        for a,b in zip(rr,rr[1:]):
            x,y=words[a],words[b];xd,xr,xw=valid[a];yd,yr,yw=valid[b]
            reason=None;removed=None
            if x>>27==0o200 and xd==(x&HALF):
                reason='self-copy';removed=a
            elif x>>27==0o200 and y>>27==0o200 and xd==(y&HALF) and yd==(x&HALF):
                reason='copy-back';removed=b
            elif xd==yd and not (yr&xw):
                reason='dead-first-register-write';removed=a
            if removed is not None and removed not in entries:
                c['shorten_'+reason]+=1
                shorten.append((p.name,oct(a),str(markers[a]),reason,oct(removed),' ; '.join(lines[markers[i]-1].strip() for i in (a,b))))
    # A wider predecessor admission for pair *inventory*, not emission.
    # The preceding explicitly encoded ADDI/SUBI is not moved. Its opcode
    # cannot skip; require matching source line and no relocation there.
    # Do not admit calls (alternate return PCs), XCT, or unknown words.
    for a in sorted(valid):
        b=a+1
        if b not in valid or b in entries or markers[b]!=markers[a]+1:
            continue
        if a==0 or a-1 in valid or a-1 in sites:continue
        prev=words[a-1];prevline=lines[markers[a]-2].strip().lower() if markers[a]>1 else ''
        if not ((prev>>27==0o271 and prevline.startswith('addi ')) or
                (prev>>27==0o275 and prevline.startswith('subi '))):continue
        x,y=words[a],words[b];xd,xr,xw=valid[a];yd,yr,yw=valid[b]
        if x>>27==y>>27==0o200 and xd==(y&HALF) and yd==(x&HALF):
            c['copy_back_after_arithmetic']+=1
            shorten.append((p.name,oct(a),str(markers[a]),'copy-back-after-arithmetic',oct(b),' ; '.join(lines[markers[i]-1].strip() for i in (a,b))))
    for mode in projections:
        vs=words[:]
        if 'zero' in mode:
            for i in valid:
                if words[i]>>27==0o201 and not words[i]&HALF and i not in entries:
                    vs[i]=(0o400<<27)|(words[i]&((1<<27)-1))
                    c[mode+'_zero']+=1
        for rr in runs:
            if len(rr)<2:continue
            if mode=='zero':continue
            v=[vs[i] for i in rr];ds=[valid[i] for i in rr]
            if mode=='ac':
                c['regions']+=1;c['region_words']+=len(rr)
                if any(independent(ds[i],ds[j]) for i in range(len(ds)) for j in range(i+1,len(ds))):c['independent_regions']+=1
            new,perm=order(v,ds,mode.replace('zero',''))
            if new!=v:
                c[mode+'_changed']+=1;c[mode+'_moved']+=sum(a!=b for a,b in zip(new,v))
                rows.append((mode,p.name,oct(rr[0]),str(len(rr)),str(markers[rr[0]]),','.join(map(str,perm)), ' ; '.join(lines[markers[i]-1].strip() for i in rr)))
                for i,x in zip(rr,new):vs[i]=x
        projections[mode][p]=raw[:40]+struct.pack('<%dQ'%len(vs),*vs)+raw[40+8*len(vs):]
    total.update(c);print(p.name,dict(c))
print('TOTAL',dict(total))
(w/'shorten-candidates.tsv').write_text(''.join('\t'.join(r)+'\n' for r in shorten))
(w/'order-candidates.tsv').write_text(''.join('\t'.join(r)+'\n' for r in rows))
# Projection is a nonlinked private copy for the existing p10fold analyzer.
# It must never be treated as an executable or a verified transformation.
for mode in ('base',*projections):
    out=w/('projection-'+mode);out.mkdir(exist_ok=True)
    ls=[]
    for i,p in enumerate(objs):
        q=out/('%02d-'%i+p.name);q.write_bytes(projections.get(mode,{}).get(p,parsed[p][0]));ls.append(str(q))
    (out/'objects.list').write_text('\n'.join(ls)+'\n')
