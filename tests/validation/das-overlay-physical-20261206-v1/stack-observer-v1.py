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
static unsigned long long das_obs_count_v1;
static unsigned das_obs_high_v1, das_obs_initial_v1, das_obs_size_v1;
static unsigned das_obs_slot_v1, das_obs_peak_v1, das_obs_bad_v1;
static int das_obs_active_v1;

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
    unsigned i, sum = 0, count = M[MM_COUNT] & RMASK;
    if (count > 136U) {
        das_obs_bad_v1 = 1U;
        return;
    }
    for (i = 0; i < count; ++i) {
        uint64 span = M[MM_EXTENTS+2U*i];
        uint64 meta = M[MM_EXTENTS+2U*i+1U];
        unsigned type = (meta >> 18) & 7U;
        unsigned owner = meta & RMASK;
        if ((type == 1U && owner == slot) ||
            (type == 3U && owner == 01000U+slot))
            sum += (span >> 18) & RMASK;
    }
    if (sum > das_obs_peak_v1)
        das_obs_peak_v1 = sum;
}

static void das_obs_instruction_v1(void)
{
    unsigned slot, words, sp;
    /* At normal user instruction entry the stack pointer is valid.
     * Parent/child overlay returns and preemption share this ABI. */
    if (FLAGS & USER) {
        if (!das_obs_match_v1(&slot, &words))
            return;
        sp = FM[017] & RMASK;
        if (!das_obs_active_v1) {
            das_obs_active_v1 = 1;
            das_obs_count_v1 = 0;
            das_obs_bad_v1 = 0;
            das_obs_peak_v1 = 0;
            das_obs_high_v1 = das_obs_initial_v1 = sp;
            das_obs_size_v1 = words;
            das_obs_slot_v1 = slot;
            das_obs_mm_v1(slot);
        }
        if (slot != das_obs_slot_v1 || words != das_obs_size_v1 ||
            sp < words-1025U || sp >= words)
            das_obs_bad_v1 = 1U;
        if (sp > das_obs_high_v1)
            das_obs_high_v1 = sp;
        ++das_obs_count_v1;
        return;
    }
    if (!das_obs_active_v1)
        return;
    /* Check actual MM descriptors at every normal kernel instruction
     * boundary. Never count unrelated process extents as DAS-owned. */
    das_obs_mm_v1(das_obs_slot_v1);
    if (kx10_pc == EXIT_PC &&
        (M[CURRENT_SLOT] & RMASK) == das_obs_slot_v1) {
        printf("\nDASOBS V1 slot=%u vm=%u own_peak=%u sp_initial=%u sp_max=%u insn=%llu bad=%u\n",
            das_obs_slot_v1, das_obs_size_v1, das_obs_peak_v1,
            das_obs_initial_v1, das_obs_high_v1,
            das_obs_count_v1, das_obs_bad_v1);
        fflush(stdout);
        das_obs_active_v1 = 0;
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
