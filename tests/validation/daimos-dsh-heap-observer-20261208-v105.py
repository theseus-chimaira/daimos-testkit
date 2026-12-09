#!/usr/bin/env python3
"""Build a private PDP-6 SIMH with a read-only DSH VM/stack observer.

Never modify or install the simulator source. The observer identifies the overlay DSH by
the matching resident manifest magic and identity in the actual active VM.
All addresses are derived from linked maps; it reads emulator memory only.
"""
import argparse
import hashlib
from pathlib import Path
import re
import shlex
import struct
import subprocess

def read_map(p):
    return {n: int(v, 8) for n, v in
            (l.split() for l in p.read_text().splitlines())}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("sims", "kernel-map", "work"):
        p.add_argument("--"+name, type=Path, required=True)
    p.add_argument("--pair", nargs=2, action="append", type=Path, required=True, metavar=("MAP", "BUNDLE"))
    p.add_argument("--proc-header", type=Path, required=True)
    a = p.parse_args()
    header = a.proc_header.read_text()
    def constant(name):
        match = re.search(r"^#define\s+"+name+r"\s+([0-9]+)[UL]*\s*$",header,re.M)
        if not match: raise ValueError(name)
        value = match.group(1)
        return int(value,8 if value.startswith("0") else 10)
    brk_offset = constant("PROC_BRK_OFFSET")
    uarea_flag = constant("PROC_F_UAREA") << constant("PROC_FLAGS_SHIFT")
    a.work.mkdir()
    m = read_map(a.kernel_map)
    pairs = []
    for mp, bundle in a.pair:
        magic, ident = struct.unpack("<2Q", bundle.read_bytes()[:16])
        d = read_map(mp)
        entry = d.get("das_overlay_open_chain_v32", d.get("das_overlay_open_v1"))
        pairs.append((d["das_overlay_manifest_v1"], magic, ident,
            entry, d["das_overlay_close_v1"], d.get("dsys_open", 0o1000000),
            d["dsys_close"], d["dsys_seek"], d.get("dsys_read_words", 0o1000000)))
    # V77 removed unused syscall wrapper symbols. The observer already
    # recognizes their direct UUO forms; an out-of-range PC cannot match.
    # Resolve the local free-list address from the exact folded machine
    # code. Check both opcodes and same relocation target, rather than
    # adding a production symbol or guessing a BSS offset.
    assert len(a.pair)==1
    mp,bundle=a.pair[0]
    d=read_map(mp)
    image=mp.with_suffix('.dxr').read_bytes()
    def instruction(pc):
        return struct.unpack_from('<Q',image,8*(3+pc-0o20))[0]
    alloc=d['dsh_heap_alloc']
    assert instruction(alloc)==0o201100000000
    assert instruction(alloc+1)>>18==0o254000
    get=instruction(alloc+1)&0o777777
    assert instruction(get+0o12)>>18==0o201100
    assert instruction(get+0o13)>>18==0o336040
    free_list=instruction(get+0o12)&0o777777
    assert free_list==instruction(get+0o13)&0o777777
    assert free_list>=0o20+(struct.unpack_from('<Q',image,8)[0]>>18)
    (a.work/'heap-layout.txt').write_text('free_list=%06o\n'%free_list)
    assert len(set(pairs)) == len(pairs)
    (a.work/"pairs.txt").write_text("\n".join(str(x) for x in pairs)+"\n")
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
    unsigned high, initial, size, peak, bad, active, high_pc, vm_peak, variant;
    unsigned brk_peak, brk_floor, brk_bad;
    unsigned io_fd, io_open, io_pending, io_ret, io_pos, io_arg, io_whence;
    unsigned heap_depth, heap_base, heap_max_live;
    unsigned heap_pc[16], heap_sp[16], heap_arg[16], heap_op[16];
};
static struct das_obs_slot_v2 observations[256];
static unsigned concurrent_peak;
static const struct { unsigned addr; uint64 magic, identity; unsigned open, close, sysopen, sysclose, seek, read; } pairs[] = {
PAIR_TABLE
};
static int das_obs_match_v1(unsigned *slotp, unsigned *wordsp, unsigned *variant)
{
    unsigned slot = M[CURRENT_SLOT] & RMASK;
    unsigned table = M[PROC_TABLE] & RMASK;
    unsigned vm, base, size, i;
    if (slot == 0 || slot >= (M[PROC_SLOTS] & RMASK) ||
        table < 020 || table + 3U*slot + 2U >= MEMSIZE)
        return 0;
    vm = table + 3U*slot + 1U;
    base = M[vm] & RMASK;
    size = (M[vm] >> 18) & RMASK;
    if (!base || base + size > MEMSIZE)
        return 0;
    for (i=0;i<sizeof(pairs)/sizeof(pairs[0]);++i) {
        if (size >= pairs[i].addr+2U &&
            M[base+pairs[i].addr] == pairs[i].magic &&
            M[base+pairs[i].addr+1U] == pairs[i].identity) {
            *slotp = slot;
            *wordsp = size;
            *variant = i+1U;
            return 1;
        }
    }
    return 0;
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

/* Read exact logical BRK only in a dispatched user context. Validate
 * the stable u-area and the floor/extent relationship before use. */
static void das_obs_brk_v28(unsigned slot, unsigned words)
{
    struct das_obs_slot_v2 *o = &observations[slot];
    unsigned table = M[PROC_TABLE] & RMASK;
    uint64 meta = M[table+3U*slot];
    unsigned u = (meta >> 18) & RMASK;
    uint64 b;
    unsigned floor, brk;
    if (!(meta & UAREA_FLAG) || !u || u+BRK_OFFSET >= MEMSIZE)
        goto bad;
    b = M[u+BRK_OFFSET];
    floor = (b >> 18) & RMASK;
    brk = b & RMASK;
    if (floor != o->size || brk < floor || brk > words ||
        ((brk+1023U)&~1023U) != words)
        goto bad;
    o->brk_floor = floor;
    if (brk > o->brk_peak) {
        o->brk_peak = brk;
        printf("\nDSHBRK variant=%u slot=%u floor=%u brk=%u heap=%u pc=%o\n",
            o->variant,slot,floor,brk,brk-floor,kx10_pc);
        fflush(stdout);
    }
    return;
bad:
    if (!o->brk_bad) {
        printf("\nDSHBRK INVALID slot=%u words=%u pc=%o\n",slot,words,kx10_pc);
        fflush(stdout);
    }
    o->brk_bad = 1U;
}

/* Observe only stable allocator returns. An outer allocator may call
 * history reclaim or trim/free recursively; retain the outer boundary.
 * Nothing is written to guest memory. */
static void das_obs_heap_v105(struct das_obs_slot_v2 *o,unsigned slot,
    unsigned sp,unsigned words)
{
    unsigned table=M[PROC_TABLE]&RMASK;
    unsigned base=M[table+3U*slot+1U]&RMASK;
    unsigned u=(M[table+3U*slot]>>18)&RMASK;
    unsigned brk=M[u+BRK_OFFSET]&RMASK;
    unsigned pc=kx10_pc, op=0, depth=o->heap_depth;
    unsigned head,at,len,last,free=0,holes=0,maxhole=0,total,live;
    if(depth && pc==o->heap_pc[depth-1] && sp+1U==o->heap_sp[depth-1]) {
        --depth;o->heap_depth=depth;
        if(!depth) {
            head=M[base+HEAP_LIST]&RMASK;
            last=o->heap_base;
            if(brk<last || brk>words) goto bad;
            at=head;
            while(at) {
                if(at<last || at+1U>=brk) goto bad;
                len=M[base+at]&RMASK;
                if(len<2U || len>brk-at)goto bad;
                free+=len;++holes;
                if(len>maxhole)maxhole=len;
                last=at+len;
                at=M[base+at+1U]&RMASK;
                if(at && at<=last)goto bad;
            }
            total=brk-o->heap_base;
            if(free>total)goto bad;
            live=total-free;
            printf("\nDSHHEAP slot=%u op=%u arg=%u ret=%llo caller=%o brk=%u live=%u free=%u holes=%u maxhole=%u\n",
                slot,o->heap_op[0],o->heap_arg[0],(unsigned long long)FM[1],pc,brk,live,free,holes,maxhole);
            if(live>o->heap_max_live)o->heap_max_live=live;
            fflush(stdout);
        }
    }
    if(pc==HEAP_ALLOC)op=1;
    else if(pc==HEAP_GROW)op=2;
    else if(pc==HEAP_TRIM)op=3;
    else if(pc==HEAP_FREE)op=4;
    if(!op)return;
    /* The interactive reserve is made before the first heap allocation;
     * worker cases without reserve likewise start at their exact floor. */
    if(!o->heap_base)o->heap_base=brk;
    if(depth>=16U || sp>=words)goto bad;
    /* Tail jumps from trim to free share the same return address/SP. */
    if(depth && sp==o->heap_sp[depth-1] &&
       (M[base+sp]&RMASK)==o->heap_pc[depth-1])return;
    o->heap_pc[depth]=M[base+sp]&RMASK;
    o->heap_sp[depth]=sp;
    o->heap_op[depth]=op;
    o->heap_arg[depth]=FM[op==2U||op==3U?2:1]&RMASK;
    o->heap_depth=depth+1;
    return;
bad:
    printf("\nDSHHEAP INVALID slot=%u pc=%o depth=%u brk=%u base=%u\n",slot,pc,depth,brk,o->heap_base);
    fflush(stdout);
    o->heap_depth=0;
}

static void das_obs_instruction_v1(void)
{
    unsigned slot, words, sp, variant, i, active = 0;
    struct das_obs_slot_v2 *o;
    if (FLAGS & USER) {
        if (!das_obs_match_v1(&slot, &words, &variant) || slot >= 256U)
            return;
        o = &observations[slot];
        sp = FM[017] & RMASK;
        if (!o->active) {
            memset(o,0,sizeof(*o));
            o->active = 1;
            o->variant = variant;
            printf("\nDSHBEGIN variant=%u slot=%u vm=%u sp=%u\n",variant,slot,words,sp);
            fflush(stdout);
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
        /* Record every new logical VM high water at a user instruction.
         * This is independent of the stack high water and physical cost. */
        if (words > o->vm_peak) {
            o->vm_peak = words;
            printf("\nDSHVM variant=%u slot=%u words=%u pc=%o\n",variant,slot,words,kx10_pc);
            fflush(stdout);
        }
        das_obs_brk_v28(slot, words);
        das_obs_heap_v105(o,slot,sp,words);
        /* The initial VM end is the fixed stack boundary. BRK can
         * increase the current VM extent without increasing stack reserve. */
        if (sp < o->size-1025U || sp >= o->size) {
            if (!o->bad) {
                printf("\nDASOBS STACK RANGE slot=%u pc=%o sp=%u vm=%u\n",
                       slot,kx10_pc,sp,words);
                fflush(stdout);
            }
            o->bad = 1U;
        }
        /* Actual returned overlay syscall counts, separately per VM.
         * Normal fixture has all standard streams open; report low FD
         * explicitly rather than silently counting a relocated fd. */
        {
            unsigned base = M[(M[PROC_TABLE]&RMASK)+3U*slot+1U]&RMASK;
            unsigned pc = kx10_pc, op = 0U, ret;
            unsigned idx = variant-1U;
            if (o->io_pending && pc == o->io_ret) {
                unsigned long long val = FM[1];
                printf("\nDSHIO variant=%u slot=%u op=%u pos=%u arg=%u whence=%u ret=%llo\n",
                    variant,slot,o->io_pending,o->io_pos,o->io_arg,o->io_whence,val);
                if (o->io_pending == 1U && val < 16U) {
                    o->io_open=1U; o->io_fd=(unsigned)val; o->io_pos=0U;
                    if (val < 3U) printf("\nDSHIO LOW FD slot=%u\n",slot);
                } else if (o->io_pending == 2U && val <= RMASK)
                    o->io_pos=(unsigned)val;
                else if (o->io_pending == 3U && val <= o->io_arg)
                    o->io_pos+=(unsigned)val;
                else if (o->io_pending == 4U)
                    o->io_open=0U;
                o->io_pending=0U;
            }
            if (!o->io_pending && sp < words) {
                ret = M[base+sp]&RMASK;
                /* Match actual open instruction to loader entry or its
                 * call sites, not every ordinary shell file operation. */
                if (IR == 041U && pc >= pairs[idx].open && pc < pairs[idx].close) {
                    op=1U; ret=(pc+1U)&RMASK;
                } else if (pc == pairs[idx].sysopen && ret >= pairs[idx].open && ret < pairs[idx].close)
                    op=1U;
                if (o->io_open && FM[1] == o->io_fd) {
                    if (pc == pairs[idx].seek) op=2U;
                    else if (IR == 055U) {op=3U; ret=(pc+1U)&RMASK;}
                    else if (IR == 042U) {op=4U; ret=(pc+1U)&RMASK;}
                    else if (pc == pairs[idx].read) op=3U;
                    else if (pc == pairs[idx].sysclose) op=4U;
                }
                if (op) {
                    o->io_pending=op; o->io_ret=ret;
                    o->io_arg=(unsigned)(op==2U ? FM[2] : op==3U ? FM[3] : 0U);
                    o->io_whence=(unsigned)(op==2U ? FM[3] : 0U);
                }
            }
        }
        if (sp > o->high) {
            printf("\nDSHSTACK variant=%u slot=%u pc=%o sp=%u initial_end=%u vm=%u\n",variant,slot,kx10_pc,sp,o->size,words); fflush(stdout);
        }
        if (sp >= o->high) {
        o->high = sp;
        o->high_pc = kx10_pc;
    }
        ++o->count;
        return;
    }
    slot = M[CURRENT_SLOT] & RMASK;
    if (slot >= 256U || !observations[slot].active) return;
    o = &observations[slot];
    das_obs_mm_v1(slot);
    if (kx10_pc == EXIT_PC) {
        printf("\nDSHEND variant=%u slot=%u initial_vm=%u vm_peak=%u own_peak=%u sp_initial=%u sp_max=%u insn=%llu bad=%u high_pc=%o\n",
               o->variant,slot,o->size,o->vm_peak,o->peak,o->initial,o->high,o->count,o->bad,o->high_pc);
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
        "MM_COUNT": m["mm_extent_count"], "MM_EXTENTS": m["mm_extents"],
        "EXIT_PC": m["proc_exit_current"],
        "UAREA_FLAG": uarea_flag, "BRK_OFFSET": brk_offset,
        "HEAP_LIST": free_list, "HEAP_ALLOC": d["dsh_heap_alloc"],
        "HEAP_GROW": d["dsh_heap_grow"], "HEAP_TRIM": d["dsh_heap_trim"],
        "HEAP_FREE": d["dsh_heap_free"],
    }
    helper = helper.replace("PAIR_TABLE", "\n".join("    {0%oU,0%oULL,0%oULL,0%oU,0%oU,0%oU,0%oU,0%oU,0%oU}," % x for x in pairs))
    for key, value in replace.items():
        helper = helper.replace(key, f"0{value:o}ULL")
    mark = "t_stat sim_instr (void)"
    assert s.count(mark) == 1
    s = s.replace(mark, helper+mark)
    marker = "       ++pdp6_opcode_count[IR];"
    assert s.count(marker) == 1
    s = s.replace(marker, marker+"\n       if (f_load_pc && f_inst_fetch && !pi_cycle && !uuo_cycle)\n           das_obs_instruction_v1();")
    out = a.work/"kx10_cpu-observer-v32.c"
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
