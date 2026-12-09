#!/usr/bin/env python3
"""Read-only SIMH instruction trace of actual EXEC paths after PID 1 starts.
Map-linked to the exact boot kernel. No guest or installed simulator changes.
"""
import argparse
import pathlib
import shlex
import subprocess as sp
p=argparse.ArgumentParser();p.add_argument('sims',type=pathlib.Path);p.add_argument('map',type=pathlib.Path);p.add_argument('work',type=pathlib.Path);a=p.parse_args()
a.work.mkdir(parents=True,exist_ok=False)
m={}
for l in a.map.read_text().splitlines():
    s=l.split()
    if len(s)==2:
        try:m[s[0]]=int(s[1],8)
        except ValueError:pass
# Trace the actual linked EXEC object from replacement entry through loader.
# Limit the trace to kernel context and a live PID 1 (not bootstrap aliases).
start=m['exec_replace_current']; end=m['mm_alloc_aligned_noreclaim']
points={m[n]:n for n in ('file_close_mask_v117','proc_fatal_close_current_v879','proc_exec_enter','vm_space_create','vm_space_destroy','vm_space_startup','mm_alloc','mm_free')}
helper=r'''
#if PDP6
static int exec_trace_active_v119;
static unsigned exec_trace_count_v119;
static void exec_trace_v119(void) {
    unsigned pc=kx10_pc, slot=M[SLOT]&RMASK;
    if ((FLAGS&USER) || slot!=1 || !M[CURPTR]) return;
    if (pc==START) exec_trace_active_v119=1;
    if (!exec_trace_active_v119 || exec_trace_count_v119>=20000) return;
    if ((pc>=START && pc<END) || POINTS) {
        ++exec_trace_count_v119;
        fprintf(stderr,"\nEXTRACE pc=%06o ac1=%012llo ac2=%012llo ac3=%012llo ac4=%012llo ac10=%012llo ac11=%012llo ac12=%012llo ac13=%012llo ac14=%012llo ac15=%012llo ac16=%012llo sp=%06llo\n",pc,(unsigned long long)FM[1],(unsigned long long)FM[2],(unsigned long long)FM[3],(unsigned long long)FM[4],(unsigned long long)FM[010],(unsigned long long)FM[011],(unsigned long long)FM[012],(unsigned long long)FM[013],(unsigned long long)FM[014],(unsigned long long)FM[015],(unsigned long long)FM[016],(unsigned long long)(FM[017]&RMASK));
    }
    if (pc==ENTER || pc==FATAL) exec_trace_active_v119=0;
}
#endif
'''
for key,value in [('POINTS',' || '.join('pc==0%o'%v for v in points)),('START','0%o'%start),('END','0%o'%end),('SLOT','0%o'%m['proc_current_slot']),('CURPTR','0%o'%m['proc_current_ptr']),('ENTER','0%o'%m['proc_exec_enter']),('FATAL','0%o'%m['proc_fatal_close_current_v879'])]:helper=helper.replace(key,value)
s=(a.sims/'PDP10/kx10_cpu.c').read_text();mark='t_stat sim_instr (void)';assert s.count(mark)==1;s=s.replace(mark,helper+mark);mark='       ++pdp6_opcode_count[IR];';assert s.count(mark)==1;s=s.replace(mark,mark+'\n       if (f_load_pc && f_inst_fetch && !pi_cycle && !uuo_cycle) exec_trace_v119();');out=a.work/'kx10_cpu-v119.c';out.write_text(s);bin=a.work/'bin';bin.mkdir();r=sp.run(['make','-n','pdp6','GCC=cc','BIN='+str(bin)+'/'],cwd=a.sims,text=True,capture_output=True,check=True);lines=[l for l in r.stdout.splitlines() if l.startswith('cc ') and 'PDP10/kx10_cpu.c' in l];assert len(lines)==1;cmd=lines[0].replace('./PDP10/kx10_cpu.c',shlex.quote(str(out)));assert cmd!=lines[0];(a.work/'command.txt').write_text(cmd+'\n');sp.run(cmd,shell=True,cwd=a.sims,check=True);print(bin/'pdp6')
