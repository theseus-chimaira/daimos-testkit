#!/usr/bin/env python3
"""Rebind V244/V105 to the unified heap, preserving BRK-only statistics."""
import sys,struct,argparse
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--binding',type=Path,required=True);p.add_argument('--template',type=Path,required=True);p.add_argument('--map',type=Path,required=True);p.add_argument('--dxr',type=Path,required=True);p.add_argument('--work',type=Path,required=True);a,rest=p.parse_known_args()
d={n:int(x,8) for n,x in (l.split() for l in a.map.read_text().splitlines())};raw=a.dxr.read_bytes();_,h,l=struct.unpack_from('<3Q',raw);image=h>>18;bss=h&0o777777
word=lambda pc:struct.unpack_from('<Q',raw,8*(3+pc-0o20))[0]
# Exact lazy-init instruction sequence: SKIPE reserve / JRST / MOVEI AC6,size /
# MOVEM AC6,reserve / SETZM reserve+1 / MOVEI AC6,reserve / MOVEM AC6,list.
found=[]
for pc in range(d['dsh_heap_alloc'],d['dsh_heap_grow']-6):
    z=[word(pc+i) for i in range(7)];r=z[0]&0o777777;n=z[2]&0o777777
    if [v>>18 for v in z]==[0o332000,0o254000,0o201300,0o202300,0o402000,0o201300,0o202300] and (z[3]&0o777777)==r and (z[4]&0o777777)==r+1 and (z[5]&0o777777)==r:found.append((r,n))
assert len(found)==1,found
r,n=found[0];assert 0o20+image<=r and r+n<=0o20+image+bss
s=a.template.read_text();old='''            at=head;
            while(at) {
                if(at<last || at+1U>=brk) goto bad;''';assert s.count(old)==1
s=s.replace(old,'''            at=head;
            /* Skip and validate the lower reserve extents. Keep BRK live/free
             * statistics comparable to the prior two-list observer. */
            {
                unsigned reserve_last=RESERVE_START;
                while(at && at<o->heap_base) {
                    if(at<reserve_last || at+1U>=RESERVE_END) goto bad;
                    len=M[base+at]&RMASK;
                    if(len<2U || len>RESERVE_END-at) goto bad;
                    reserve_last=at+len;
                    at=M[base+at+1U]&RMASK;
                    if(at && at<=reserve_last) goto bad;
                }
            }
            while(at) {
                if(at<last || at+1U>=brk) goto bad;''').replace('RESERVE_START',str(r)+'U').replace('RESERVE_END',str(r+n)+'U');t=a.work.parent/('template-'+a.work.name+'-v277.py');t.write_text(s);print('reserve',r,n,flush=True)
sys.argv=[str(a.binding),'--template',str(t),'--map',str(a.map),'--dxr',str(a.dxr),'--work',str(a.work)]+rest
exec(compile(a.binding.read_text(),str(a.binding),'exec'),{'__name__':'__main__','__file__':str(a.binding)})
