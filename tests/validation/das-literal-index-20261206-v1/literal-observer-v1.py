#!/usr/bin/env python3
"""Build a private PDP-6 SIMH with a read-only DAS instruction-boundary observer.

Never modify or install the simulator source. The observer identifies DAS by
the matching resident manifest magic and identity in the actual active VM.
All addresses are derived from linked maps; it reads emulator memory only.
"""
import argparse
import hashlib
from pathlib import Path
import shlex
import struct
import subprocess

def read_map(p):
    return {n: int(v, 8) for n, v in
            (l.split() for l in p.read_text().splitlines())}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("sims", "kernel-map", "das-map", "bundle", "work"):
        p.add_argument("--"+name, type=Path, required=True)
    a = p.parse_args()
    a.work.mkdir()
    m = read_map(a.kernel_map)
    d = read_map(a.das_map)
    magic, ident = struct.unpack("<2Q", a.bundle.read_bytes()[:16])
    source = a.sims / "PDP10/kx10_cpu.c"
    raw = source.read_bytes()
    (a.work/"original-sha256.txt").write_text(hashlib.sha256(raw).hexdigest()+"\n")
    s = raw.decode("ascii").replace("\r\n","\n")
    # Definitions inserted immediately before the CPU's main function,
    # after memory and register declarations.
    helper = r'''
#if PDP6
/* Test-only observer. Does not write guest memory or CPU registers. */
struct das_obs_slot_v2 {
    unsigned long long count;
    unsigned high, initial, size, peak, bad, active;
    unsigned io_fd, io_open, io_pending, io_ret, io_pos;
    unsigned io_arg, io_whence;
};
static struct das_obs_slot_v2 observations[256];
static unsigned concurrent_peak;
static int das_obs_match_v1(unsigned *slotp, unsigned *wordsp)
{
    unsigned slot = M[CURRENT_SLOT] & RMASK;
    unsigned table = M[PROC_TABLE] & RMASK;
    unsigned vm, base, size;
    if (slot == 0 || slot >= (M[PROC_SLOTS] & RMASK) ||
        table < 020 || table + 3U*slot + 2U >= MEMSIZE)
        return 0;
    vm = table + 3U*slot + 1U;
    base = M[vm] & RMASK;
    size = (M[vm] >> 18) & RMASK;
    if (!base || size < MANIFEST+2U || base + size > MEMSIZE ||
        M[base+MANIFEST] != MAGIC_WORD ||
        M[base+MANIFEST+1U] != ID_WORD)
        return 0;
    *slotp = slot;
    *wordsp = size;
    return 1;
}

static void das_obs_mm_v1(unsigned slot)
{
    struct das_obs_slot_v2 *o = &observations[slot];
    unsigned i, sum = 0, count = M[MM_COUNT] & RMASK;
    if (count > 136U) { o->bad = 1U; return; }
    for (i = 0; i < count; ++i) {
        uint64 span = M[MM_EXTENTS+2U*i];
        uint64 meta = M[MM_EXTENTS+2U*i+1U];
        unsigned type = (meta >> 18) & 7U, owner = meta & RMASK;
        if ((type == 1U && owner == slot) ||
            (type == 3U && owner == 01000U+slot))
            sum += (span >> 18) & RMASK;
    }
    if (sum > o->peak) o->peak = sum;
}

/* Match the counted SIXBIT name of the private literal file. */
static int das_literal_path_v15(unsigned base, unsigned size, unsigned addr)
{
    unsigned n,i,c;
    if (addr >= size) return 0;
    n=M[base+addr]&RMASK;
    if (n<8U || n>102U || 1U+(n+5U)/6U>size-addr) return 0;
    for (i=n-8U;i<n;++i) {
        c=(M[base+addr+1U+i/6U]>>(30U-6U*(i%6U)))&077U;
        c+=040U;
        if (i==n-8U ? c!='D' : i==n-1U ? c!='T' : c<'0'||c>'7')
            return 0;
    }
    return 1;
}

static void das_obs_instruction_v1(void)
{
    unsigned slot, words, sp, i, active = 0;
    struct das_obs_slot_v2 *o;
    if (FLAGS & USER) {
        if (!das_obs_match_v1(&slot, &words) || slot >= 256U)
            return;
        o = &observations[slot];
        sp = FM[017] & RMASK;
        if (!o->active) {
            memset(o,0,sizeof(*o));
            o->active = 1;
            o->initial = o->high = sp;
            o->size = words;
            das_obs_mm_v1(slot);
            for (i=1;i<256U;++i) active += observations[i].active;
            if (active > concurrent_peak) {
                concurrent_peak = active;
                printf("\nDASOBS CONCURRENT %u\n",active);
                fflush(stdout);
            }
        }
        if (words != o->size || sp < words-1025U || sp >= words) {
            if (!o->bad) {
                printf("\nDASOBS STACK RANGE slot=%u pc=%o sp=%u vm=%u\n",
                       slot,kx10_pc,sp,words);
                fflush(stdout);
            }
            o->bad = 1U;
        }
        /* Track only the descriptor opened by das_overlay_open.
         * KCC uses AC1..3 for syscall arguments, AC1 for result,
         * and the return PC at the top of the user stack. Match
         * completions by slot and return PC across preemption. */
        {
            unsigned base = M[(M[PROC_TABLE]&RMASK)+3U*slot+1U]&RMASK;
            unsigned pc = kx10_pc;
            if (o->io_pending && pc == o->io_ret) {
                unsigned long long val = FM[1];
                printf("\nDASLITIO slot=%u op=%u pos=%u arg=%u whence=%u ret=%llo\n",
                       slot,o->io_pending,o->io_pos,o->io_arg,o->io_whence,val);
                if (o->io_pending == 1U && val < 16U) {
                    o->io_open=1U; o->io_fd=(unsigned)val; o->io_pos=0U;
                } else if (o->io_pending == 2U && val <= RMASK)
                    o->io_pos=(unsigned)val;
                else if (o->io_pending == 3U && val <= o->io_arg)
                    o->io_pos+=(unsigned)val;
                else if (o->io_pending == 4U)
                    o->io_open=0U;
                o->io_pending=0U;
            }
            if (!o->io_pending && sp < words) {
                unsigned ret = M[base+sp]&RMASK;
                unsigned op = 0U;
                /* DLINK relaxes one-instruction system call stubs
                 * to inline UUOs. The seek wrapper is still called.
                 * Observe both forms, including the actual return AC1. */
                if (IR == 041U && das_literal_path_v15(base,words,(unsigned)FM[1])) {
                    op=1U; ret=(pc+1U)&RMASK;
                } else if (pc == OPEN_PC && das_literal_path_v15(base,words,(unsigned)FM[1]))
                    op=1U;
                if (o->io_open && FM[1] == o->io_fd) {
                    if (pc == SEEK_PC) op=2U;
                    else if (IR == 055U) { op=3U; ret=(pc+1U)&RMASK; }
                    else if (IR == 042U) { op=4U; ret=(pc+1U)&RMASK; }
                    else if (pc == READ_PC) op=3U;
                    else if (pc == CLOSE_PC) op=4U;
                }
                if (op) {
                    o->io_pending=op; o->io_ret=ret;
                    o->io_arg=(unsigned)(op==2U ? FM[2] : op==3U ? FM[3] : 0U);
                    o->io_whence=(unsigned)(op==2U ? FM[3] : 0U);
                }
            }
        }
        if (kx10_pc == COLD_GATE) {
            printf("\nDASCOLD slot=%u operation=%llu\n",
                   slot,(unsigned long long)FM[1]);
        }
        if (sp > o->high) o->high = sp;
        ++o->count;
        return;
    }
    slot = M[CURRENT_SLOT] & RMASK;
    if (slot >= 256U || !observations[slot].active) return;
    o = &observations[slot];
    das_obs_mm_v1(slot);
    if (kx10_pc == EXIT_PC) {
        printf("\nDASOBS V1 slot=%u vm=%u own_peak=%u sp_initial=%u sp_max=%u insn=%llu bad=%u\n",
               slot,o->size,o->peak,o->initial,o->high,o->count,o->bad);
        fflush(stdout);
        o->active = 0;
    }
}
#endif

'''
    replace = {
        "CURRENT_SLOT": m["proc_current_slot"],
        "PROC_TABLE": m["proc_table"],
        "PROC_SLOTS": m["proc_slots"],
        "MANIFEST": d["das_overlay_manifest_v1"],
        "MAGIC_WORD": magic, "ID_WORD": ident,
        "MM_COUNT": m["mm_extent_count"], "MM_EXTENTS": m["mm_extents"],
        "EXIT_PC": m["proc_exit_current"],
        "COLD_GATE": d["das_cold_call_v1"],
        "LOADER_OPEN": d["das_overlay_open_v1"],
        "LOADER_CLOSE": d["das_overlay_close_v1"],
        "OPEN_PC": d["dsys_open"], "CLOSE_PC": d["dsys_close"],
        "SEEK_PC": d["dsys_seek"], "READ_PC": d["dsys_read_words"],
    }
    for key, value in replace.items():
        helper = helper.replace(key, f"0{value:o}ULL")
    mark = "t_stat sim_instr (void)"
    assert s.count(mark) == 1
    s = s.replace(mark, helper+mark)
    marker = "       ++pdp6_opcode_count[IR];"
    assert s.count(marker) == 1
    s = s.replace(marker, marker+"\n       if (f_load_pc && f_inst_fetch && !pi_cycle && !uuo_cycle)\n           das_obs_instruction_v1();")
    out = a.work/"kx10_cpu-observer-v1.c"
    out.write_text(s, encoding="ascii")
    bindir = a.work/"bin"
    bindir.mkdir()
    result = subprocess.run(["make", "-n", "pdp6", "GCC=cc",
                             "BIN="+str(bindir)+"/"],
                            cwd=a.sims, text=True, capture_output=True,
                            check=True)
    (a.work/"make-dry-run.txt").write_text(result.stdout+result.stderr)
    lines = [l for l in result.stdout.splitlines()
             if l.startswith("cc ") and "PDP10/kx10_cpu.c" in l]
    if len(lines) != 1:
        raise ValueError("unexpected SIMH compile command")
    # The make recipe contains shell substitutions (sdl2-config) and
    # escaped preprocessor strings. Preserve its original shell semantics.
    cmd = lines[0].replace("./PDP10/kx10_cpu.c", shlex.quote(str(out)))
    if cmd == lines[0]:
        raise ValueError("CPU source substitution failed")
    (a.work/"command.txt").write_text(cmd+"\n")
    subprocess.run(cmd, shell=True, cwd=a.sims, check=True)
    print(bindir/"pdp6")

if __name__ == "__main__":
    main()
