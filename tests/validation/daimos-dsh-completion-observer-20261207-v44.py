#!/usr/bin/env python3
"""Private PDP-6 SIMH: count actual user UUOs during dsh_complete.

Usage: script SIMS KCORE_MAP DSH_MAP DSH_DXR WORK
No writes to guest memory, source checkout or installed simulator.
"""
from pathlib import Path
import shlex
import struct
import subprocess
import sys


def symbols(path):
    return {name: int(value, 8) for name, value in
            (line.split() for line in path.read_text().splitlines())}


def main():
    sims, kernel_map, shell_map, dxr, work = map(Path, sys.argv[1:])
    k = symbols(kernel_map)
    d = symbols(shell_map)
    raw = dxr.read_bytes()
    entry = d['dsh_complete']
    # DXR has three header words; image origin is 020. Compare the
    # instruction halves at entry, independent of right-half relocation.
    signature = struct.unpack_from('<8Q', raw, 8*(3+entry-0o20))
    assert signature[0] == 0o200300000002 and signature[1] == 0o200100000003
    work.mkdir()
    helper = r'''
#if PDP6
struct completion_v44_trace {
    unsigned active, ret, sp, base, mode, calls, bad, high;
};
static struct completion_v44_trace completion_v44[256];
static const unsigned completion_v44_signature[] = { SIGNATURE };
static void completion_v44_tick(void)
{
    unsigned slot, table, base, size, sp, pc, i;
    struct completion_v44_trace *t;
    if (!(FLAGS & USER)) return;
    slot = M[CURRENT_SLOT] & RMASK;
    table = M[PROC_TABLE] & RMASK;
    if (!slot || slot >= 256U || slot >= (M[PROC_SLOTS]&RMASK) ||
        table+3U*slot+2U >= MEMSIZE) return;
    base = M[table+3U*slot+1U]&RMASK;
    size = (M[table+3U*slot+1U]>>18)&RMASK;
    pc = kx10_pc;
    sp = FM[017]&RMASK;
    t = &completion_v44[slot];
    if (!t->active) {
        if (pc != ENTRY || size < ENTRY+8U || base+size > MEMSIZE ||
            sp >= size) return;
        for (i=0;i<8U;++i)
            if ((M[base+ENTRY+i]>>18) != completion_v44_signature[i]) return;
        memset(t,0,sizeof(*t));
        t->active=1U; t->ret=M[base+sp]&RMASK; t->sp=sp;
        t->base=base; t->mode=FM[1]&RMASK; t->high=sp;
        printf("\nCOMP44 BEGIN slot=%u mode=%o sp=%u vm=%u\n",slot,t->mode,sp,size);
    } else if (pc == t->ret && sp+1U == t->sp) {
        printf("\nCOMP44 END slot=%u mode=%o calls=%u forbidden=%u stack=%u\n",
            slot,t->mode,t->calls,t->bad,t->high-t->sp);
        fflush(stdout);
        t->active=0U; return;
    }
    if (sp>t->high) t->high=sp;
    if (IR>=040U && IR<=077U) {
        ++t->calls;
        printf("\nCOMP44 UUO slot=%u op=%o ac1=%llo\n",slot,IR,(unsigned long long)FM[1]);
        /* Permit only the filesystem and terminal operations required
         * by completion. All other calls, including process control,
         * RUN, WAIT, PIPE and BRK, are unexpected. */
        if (IR!=041U && IR!=042U && IR!=046U && IR!=047U &&
            IR!=050U && IR!=055U && IR!=062U) ++t->bad;
    }
}
#endif
'''
    for key, value in {'CURRENT_SLOT': k['proc_current_slot'],
                       'PROC_TABLE': k['proc_table'],
                       'PROC_SLOTS': k['proc_slots'], 'ENTRY': entry}.items():
        helper = helper.replace(key, '0%oU' % value)
    helper = helper.replace('SIGNATURE', ','.join('0%oU' % (x>>18) for x in signature))
    source = (sims/'PDP10/kx10_cpu.c').read_text(encoding='ascii')
    marker = 't_stat sim_instr (void)'
    hook = '       ++pdp6_opcode_count[IR];'
    assert source.count(marker) == source.count(hook) == 1
    source = source.replace(marker, helper+marker).replace(hook, hook+
        '\n       if (f_load_pc && f_inst_fetch && !pi_cycle && !uuo_cycle) completion_v44_tick();')
    out = work/'kx10_cpu-observer-v44.c'
    out.write_text(source, encoding='ascii')
    bindir = work/'bin'
    bindir.mkdir()
    dry = subprocess.check_output(['make','-n','pdp6','GCC=cc','BIN='+str(bindir)+'/'],
                                  cwd=sims,text=True)
    lines = [line for line in dry.splitlines() if line.startswith('cc ') and 'PDP10/kx10_cpu.c' in line]
    assert len(lines)==1
    cmd = lines[0].replace('./PDP10/kx10_cpu.c',shlex.quote(str(out)))
    assert cmd!=lines[0]
    (work/'command.txt').write_text(cmd+'\n')
    subprocess.run(cmd,cwd=sims,shell=True,check=True)
    print(bindir/'pdp6')


if __name__ == '__main__':
    main()
