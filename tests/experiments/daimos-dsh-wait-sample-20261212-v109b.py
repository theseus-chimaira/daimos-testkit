#!/usr/bin/env python3
"""V109b: retain syscall-entry samples independently of sleep evidence."""
import pathlib,sys
w=pathlib.Path(sys.argv[1])
a=w/'observer/kx10_cpu-observer-v109.c'
s=a.read_text()
needle='static struct das_wait_sample_v109 das_wait_v109[256];'
assert s.count(needle)==1
s=s.replace(needle,needle+'\nstatic unsigned das_wait_pending_slot_v109;')
# Separate emission from detection. Report all exact veneer entries after
# traversal, including explicitly unknown snapshots, independently of
# scheduling. The physical scan remains at observed PROC_SLEEP.
needle='if(!o->heap_base || o->heap_depth) return;'
assert s.count(needle)==1
s=s.replace(needle,'das_wait_pending_slot_v109=slot;\n    if(!o->heap_base || o->heap_depth) goto entry;')
i=s.index('    at=M[base+024411ULL]&RMASK;',s.index('static void das_wait_entry_v109'))
j=s.index('\n}',i)
part=s[i:j].replace('return;','goto entry;')
part+=r'''
entry:
    printf("\nDSHCALL109 slot=%u pc=%o caller=%o arg=%u line=%u sp=%u floor=%u brk=%u vm=%u known=%u lowerlive=%u upperlive=%u lowerfree=%u upperfree=%u heapcall=%u\n",
           slot,q->pc,q->caller,q->fd,q->line,q->sp,q->initial_end,
           q->brk,q->words,q->known,q->lower_live,q->upper_live,
           q->lower_free,q->upper_free,q->heap_in_call);
    fflush(stdout);'''
s=s[:i]+part+s[j:]
# Observe the most recent syscall's process before the normal
# user/kernel split, also when a different slot has already dispatched.
needle='    struct das_obs_slot_v2 *o;\n    if (FLAGS & USER) {'
assert s.count(needle)==1
s=s.replace(needle,'''    struct das_obs_slot_v2 *o;
    if(das_wait_pending_slot_v109) {
        das_wait_sleep_v109(das_wait_pending_slot_v109);
        if(!das_wait_v109[das_wait_pending_slot_v109].pending)
            das_wait_pending_slot_v109=0;
    }
    if (FLAGS & USER) {''')
# The initial V109 had a numeric-address filter. Independently validate
# the fetched UUO opcode and admit exact veneer addresses only. The
# instruction observer runs before the monitor UUO dispatch.
needle='    if(kx10_pc!=043U && kx10_pc!=053U && kx10_pc!=037U)\n        return;'
assert s.count(needle)==1
s=s.replace(needle,'''    if(kx10_pc!=043U && kx10_pc!=053U && kx10_pc!=037U)
        return;
    if((MB>>27)!=061U && (MB>>27)!=075U && (MB>>27)!=055U)
        return;''')
b=w/'observer/kx10_cpu-observer-v109b.c';b.write_text(s)
c=(w/'observer/command.sh').read_text().replace(str(a),str(b)).replace('/bin/pdp6','/bin/pdp6-v109b')
(w/'observer/command-v109b.sh').write_text(c)
