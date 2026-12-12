#!/usr/bin/env python3
"""Read-only wait census using the exact V107 V385 observer.

Snapshot allocated extents and stack address span at the selected
veneer entry; report only when the kernel publishes PROC_SLEEP for
the same active slot. This is diagnostic accounting, not a verifier
of pointer liveness, safe compaction or a modified DROP implementation.
"""
import pathlib
import re
import struct
import sys
import hashlib

old,work,header=map(pathlib.Path,sys.argv[1:])
src=old/'observer/kx10_cpu-observer-v107.c'
s=src.read_text()
raw=(work/'retune/dsh.dxr').read_bytes()
assert raw==(old/'retune/dsh.dxr').read_bytes()
assert hashlib.sha256(raw).hexdigest()=='53c94a4c747573ebd984487bdd18aaa70d4ae114aa43a59a0108f5023e08e0f7'
m={n:int(v,8) for n,v in (l.split() for l in
    (work/'retune/dsh.map').read_text().splitlines())}
assert (work/'retune/dsh.map').read_bytes()==(old/'retune/dsh.map').read_bytes()
h=header.read_text()
for key,value in [('PROC_SLEEP',3),('PROC_STATE_SHIFT',33),
                  ('PROC_STATE_MASK',7),('PROC_WAIT_SHIFT',31),
                  ('PROC_WAIT_MASK',3),('PROC_BRK_OFFSET',0o507),
                  ('PROC_WORDS',3),('PROC_F_UAREA',2)]:
    z=re.search(r'^#define\s+'+key+r'\s+([0-9]+)[UL]*\s*$',h,re.M)
    assert z and int(z[1],8 if z[1].startswith('0') else 10)==value,key
for name,opcode in [('dsys_readchar',0o61),('dsys_wait',0o75),
                    ('dsys_read_words',0o55)]:
    a=struct.unpack_from('<Q',raw,8*(3+m[name]-16))[0]
    assert a>>27==opcode,name
needle='static void das_obs_instruction_v1(void)'
assert s.count(needle)==1
# Reuse the V107 bound addresses and free-list traversal contract.
helper=r"""
/* V109: diagnostics of stable user-call boundaries only.
 * An allocated stack frame may contain dead locals. Count its entire
 * address span conservatively; do not infer liveness from nonzero bits.
 * No guest writes, changed execution, or new admission checks. */
struct das_wait_sample_v109 {
    unsigned pending,pc,caller,fd,sp,initial_end,brk,words;
    unsigned lower_free,upper_free,lower_live,upper_live,known,line;
    unsigned base,heap_in_call;
};
static struct das_wait_sample_v109 das_wait_v109[256];
static void das_wait_entry_v109(struct das_obs_slot_v2 *o,unsigned slot,
                               unsigned sp,unsigned words)
{
    struct das_wait_sample_v109 *q=&das_wait_v109[slot];
    unsigned table=M[022553ULL]&RMASK;
    unsigned base=M[table+3U*slot+1U]&RMASK;
    unsigned u=(M[table+3U*slot]>>18)&RMASK;
    unsigned at,len,end,last,lo=10586U,hi=o->size-1024U;
    q->pending=0;
    if(kx10_pc!=READCHAR && kx10_pc!=WAIT && kx10_pc!=READWORDS)
        return;
    if(!base || !u || u+0507ULL>=MEMSIZE || sp<hi || sp>=o->size)
        return;
    memset(q,0,sizeof(*q));
    q->pc=kx10_pc;q->caller=M[base+sp]&RMASK;
    q->fd=FM[1]&RMASK;q->sp=sp;q->initial_end=o->size;
    q->brk=M[u+0507ULL]&RMASK;q->words=words;q->base=base;
    q->line=M[base+LINE]&RMASK;q->heap_in_call=o->heap_depth;
    if(q->brk<o->size || q->brk>words) return;
    q->pending=1;
    if(!o->heap_base || o->heap_depth) return;
    at=M[base+024411ULL]&RMASK;
    last=lo;
    while(at) {
        if(at<last || at>=q->brk) return;
        end=at<o->size?hi:q->brk;
        if(at>=end || end-at<2U) return;
        len=M[base+at]&RMASK;
        if(len<2U || len>end-at) return;
        if(at<o->size) q->lower_free+=len;
        else q->upper_free+=len;
        last=at+len;
        at=M[base+at+1U]&RMASK;
        if(at && at<=last) return;
    }
    if(q->lower_free>hi-lo || q->upper_free>q->brk-o->size) return;
    q->lower_live=hi-lo-q->lower_free;
    q->upper_live=q->brk-o->size-q->upper_free;
    q->known=1;
}

static void das_wait_sleep_v109(unsigned slot)
{
    struct das_wait_sample_v109 *q=&das_wait_v109[slot];
    unsigned table=M[022553ULL]&RMASK;
    uint64 sched,meta,vm;
    unsigned i,count,apr=0,packed=0,uarea=0,spanwords,owner,type;
    if(!q->pending) return;
    sched=M[table+3U*slot+2U];
    if(((sched>>33)&7U)!=3U) return;
    meta=M[table+3U*slot];vm=M[table+3U*slot+1U];
    /* Do not interpret an in-flight transition as stable ownership. */
    if((meta & 0200000ULL) || !(meta & 0400000ULL)) return;
    q->pending=0;
    count=M[022167ULL]&RMASK;
    if(count>136U) return;
    for(i=0;i<count;++i) {
        uint64 e=M[022602ULL+2U*i+1U];
        type=(e>>18)&7U;owner=e&RMASK;
        spanwords=(M[022602ULL+2U*i]>>18)&RMASK;
        if(type==1U && owner==slot) apr+=spanwords;
        if(type==4U && owner==slot) packed+=spanwords;
        if(type==3U && owner==01000U+slot) uarea+=spanwords;
    }
    printf("\nDSHWAIT109 slot=%u pc=%o caller=%o arg=%u line=%u sp=%u floor=%u brk=%u vm=%u known=%u lowerlive=%u upperlive=%u lowerfree=%u upperfree=%u heapcall=%u waitclass=%u apr=%u packed=%u uarea=%u samevm=%u\n",
           slot,q->pc,q->caller,q->fd,q->line,q->sp,q->initial_end,
           q->brk,q->words,q->known,q->lower_live,q->upper_live,
           q->lower_free,q->upper_free,q->heap_in_call,
           (unsigned)((sched>>31)&3U),apr,packed,uarea,
           (unsigned)((vm&RMASK)==q->base && (vm>>18)==q->words));
    fflush(stdout);
}
"""
for k,n in [('READCHAR','dsys_readchar'),('WAIT','dsys_wait'),
            ('READWORDS','dsys_read_words'),('LINE','dsh_transient_v43')]:
    helper=re.sub(r'\b'+k+r'\b','0%oU'%m[n],helper)
s=s.replace(needle,helper+'\n'+needle)
needle='das_obs_heap_v105(o,slot,sp,words);'
assert s.count(needle)==1
s=s.replace(needle,needle+'\n        das_wait_entry_v109(o,slot,sp,words);')
needle='o = &observations[slot];\n    /* V106: not measured. */'
assert s.count(needle)==1
s=s.replace(needle,'o = &observations[slot];\n    das_wait_sleep_v109(slot);\n    /* V106: not measured. */')
needle='o->active = 0;\n    }'
assert s.count(needle)==1
s=s.replace(needle,'o->active = 0;\n        das_wait_v109[slot].pending=0;\n    }')
dest=work/'observer/kx10_cpu-observer-v109.c'
dest.write_text(s)
(work/'observer/identity.txt').write_text((old/'observer/identity.txt').read_text()+
    'wait sample: readchar=%06o wait=%06o readwords=%06o line=%06o\n'%tuple(m[n] for n in ('dsys_readchar','dsys_wait','dsys_read_words','dsh_transient_v43')))
cmd=(old/'observer/command.sh').read_text().replace(str(src),str(dest)).replace(str(old/'observer/bin/pdp6'),str(work/'observer/bin/pdp6'))
(work/'observer/command.sh').write_text(cmd)
