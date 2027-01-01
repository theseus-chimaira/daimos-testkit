#!/usr/bin/env python3
"""Exercise explicit TEXT-region GC using the actual host DAS/DLINK/DARC."""
import os
import pathlib
import struct
import subprocess
import tempfile

repo = pathlib.Path(os.environ.get("DAIMOS_REPO", str(pathlib.Path(__file__).resolve().parents[3] / "DAIMOS")))
tools = repo.parent / "daimos-tools"
das_src = repo.parent / "das"
tmp = pathlib.Path(os.environ.get("TMPDIR") or str(pathlib.Path.home() / "tmp"))
tmp.mkdir(parents=True, exist_ok=True)
work = pathlib.Path(tempfile.mkdtemp(prefix="dlink-regions.", dir=tmp))
print("Evidence:", work, flush=True)
cc = os.environ.get("HOST_CC", "cc")
for name in ("dlink", "darc", "pdp10-objdump"):
    subprocess.run([cc, "-std=c99", "-O2", "-Wall", "-Wextra", "-Werror", "-o", str(work / name),
                    str(tools / (name + ".c")), str(tools / "dobj.c")], check=True)
subprocess.run([cc, "-std=c99", "-O2", "-DDAS_HOST", "-o", str(work / "das"), str(das_src / "das.c")], check=True)
checks = 0


def run(name, *args, fail=False):
    global checks
    result = subprocess.run([str(work / name), *map(str, args)], capture_output=True, text=True)
    assert (result.returncode != 0) == fail, (name, args, result.stdout, result.stderr)
    checks += 1
    return result


def asm(name, source, fail=False):
    p = work / (name + ".s")
    p.write_text(source, encoding="ascii")
    o = p.with_suffix(".dobj")
    run("das", "-F", "-C", "-O", o, p, fail=fail)
    assert o.exists() != fail
    return o


def arc(name, *objects):
    p = work / (name + ".darc")
    run("darc", "-o", p, *objects)
    return p


def link(name, *objects, opts=(), base="020", fail=False):
    p = work / (name + ".dxr")
    m = p.with_suffix(".map")
    r = run("dlink", "-b", base, "-o", p, "-M", m, *opts, *objects, fail=fail)
    assert p.exists() != fail and m.exists() != fail
    return p, m, r.stderr


def equivalent(actual, reference):
    assert actual[0].read_bytes() == reference[0].read_bytes(), (actual, reference)
    assert actual[1].read_text() == reference[1].read_text(), (actual, reference)


def names(result):
    return {line.split()[0] for line in result[1].read_text().splitlines()}


start = ".text\n.entry START\n.globl START,LIVE,CALLBACK\n"
root_code = "START: pushj 17,LIVE\n halt .\n"
live_code = "LIVE: pushj 17,private\n popj 17,\n"
private_code = "private: movei 1,42\n popj 17,\n"
cb_code = "CALLBACK: popj 17,\n"
data = ".data\n.word CALLBACK\n.bss\n.block 2\n"


def region(code):
    return ".gcstart\n" + code + ".gcend\n"


annotated = asm("annotated", start + ".globl DEAD\n" + region(root_code) +
                region("DEAD: pushj 17,UNRESOLVED\n pushj 17,cycle\n popj 17,\n") +
                region(live_code) + region("cycle: jrst DEAD\n") + region(private_code) +
                region(cb_code) + data)
reference = asm("reference", start + root_code + live_code + private_code + cb_code + data)
for base in ("020", "0"):
    actual = link("strip-" + base, annotated, opts=("--strip-unused",), base=base)
    equivalent(actual, link("reference-" + base, reference, base=base))
    assert names(actual) == {"START", "LIVE", "CALLBACK"}
    assert "stripped 2 TEXT regions, 4 words" in actual[2]
link("unstripped-unresolved", annotated, fail=True)
link("required-unresolved", annotated, opts=("--strip-unused", "--keep-symbol", "DEAD"), fail=True)

# No GC means metadata does not change the linked image.
legacy = asm("legacy", ".text\n.entry START\n.globl START,KEEP\n" + root_code.replace("LIVE", "KEEP") + "KEEP: popj 17,\n")
tagged = asm("tagged", ".text\n.entry START\n.globl START,KEEP\n" + region(root_code.replace("LIVE", "KEEP")) + region("KEEP: popj 17,\n"))
equivalent(link("normal-tagged", tagged), link("normal-legacy", legacy))
assert "gc-region:" in run("pdp10-objdump", "-h", tagged).stdout

# Archive framing, live external edges, dead imports and local aliases.
caller = asm("caller", ".text\n.entry START\nSTART: pushj 17,A\n halt .\n")
member = asm("member", ".text\n.abi native71\n.globl A,B,ALIAS,UNUSED\n" +
             region("UNUSED: pushj 17,NOTFOUND\n popj 17,\n") +
             region("A: pushj 17,LATER\n pushj 17,B\n popj 17,\n") +
             region("B:\nALIAS: popj 17,\n"))
later = asm("later", ".text\n.globl LATER\nLATER: popj 17,\n")
archive = arc("library", member, later)
member_ref = asm("member-ref", ".text\n.abi native71\n.globl A,B,ALIAS\nA: pushj 17,LATER\n pushj 17,B\n popj 17,\nB:\nALIAS: popj 17,\n")
equivalent(link("archive-strip", caller, archive, opts=("--strip-unused",)),
           link("archive-reference", caller, arc("library-ref", member_ref, later)))

# Separate import/keep roots retain only the selected region.
extra = asm("extra", ".text\n.globl A,B,C\n" + region("A: popj 17,\n") + region("B: popj 17,\n") + region("C: popj 17,\n"))
main = asm("main", ".text\n.entry START\nSTART: halt .\n")
overlay = asm("overlay", ".text\n pushj 17,C\n popj 17,\n")
assert names(link("keep-roots", main, extra, opts=("--strip-unused", "--keep-symbol", "B", "--keep-imports", overlay))) == {"START", "B", "C"}
assert names(link("implicit", extra, opts=("--strip-unused",))) == {"A"}

# Weak references never extract an archive, but rebind when a strong
# provider is loaded to satisfy a different live relocation.
weak = asm("weak", ".text\n.weak A\n" + region("A: movei 1,1\n popj 17,\n"))
strong = asm("strong", ".text\n.globl A,B,C\n" + region("A: movei 1,2\n popj 17,\n") + region("B: popj 17,\n") + region("C: popj 17,\n"))
weak_caller = asm("weak-caller", ".text\n.entry START\n.weak A\nSTART: pushj 17,A\n pushj 17,B\n halt .\n")
bound = link("weak-rebind", weak_caller, weak, arc("strong-library", strong), opts=("--strip-unused",))
assert names(bound) == {"START", "A", "B"}
assert "stripped 1 TEXT regions, 1 words" in bound[2]

# A strong reference that initially binds to an explicit weak definition
# must also be re-visited when a later extraction changes that binding.
strong_caller = asm("strong-caller", ".text\n.entry START\nSTART: pushj 17,A\n pushj 17,B\n halt .\n")
rebound = link("strong-rebind", strong_caller, weak, arc("strong-library-again", strong), opts=("--strip-unused",))
assert names(rebound) == {"START", "A", "B"}
assert "stripped 1 TEXT regions, 1 words" in rebound[2]

# A named address with a nonzero addend pins the provider's layout.
displaced = asm("displaced", ".text\n.entry START\nSTART: movei 1,A+1\n halt .\n")
assert names(link("addend", displaced, extra, opts=("--strip-unused",))) == {"START", "A", "B", "C"}

# DOBJ3 full-word local addresses must follow the compacted TEXT layout.
word_header = ".text\n.entry START\n.globl START,LIVE\n"
word_start = "START: halt .\n"
word_live = "LIVE: popj 17,\n"
word_data = ".data\n.word %WORD36(LIVE,0)\n"
word_tagged = asm("word-tagged", word_header + region(word_start) +
                  region("dead: popj 17,\n") + region(word_live) + word_data)
word_ref = asm("word-ref", word_header + word_start + word_live + word_data)
equivalent(link("word-strip", word_tagged, opts=("--strip-unused",)),
           link("word-reference", word_ref))
word_pin = asm("word-pin", word_header + region(word_start) +
               region("dead: popj 17,\n") + region(word_live) +
               word_data.replace(",0)", ",1)"))
equivalent(link("word-pin-strip", word_pin, opts=("--strip-unused",)),
           link("word-pin-normal", word_pin))

# Compiler word alignment is a no-op on PDP-10 word addresses.
aligned = asm("aligned", ".text\n.entry START\n" +
              region(".align 2\nSTART: halt .\n"))
equivalent(link("aligned-strip", aligned, opts=("--strip-unused",)),
           link("aligned-normal", aligned))

# Region GC and folding share layout. Drop a fold only when its original
# donor or anchor intersects a dead region; retain valid live folds.
folded = asm("folded", ".text\n.globl A,B,C\n" + region("A: popj 17,\n") + region("B: popj 17,\n") + region("C: popj 17,\n"))
plan = work / "regions.fold"
plan.write_text("P10FOLD1\nFOLD\t%s\t0\t%s\t1\t1\n" % (folded, folded))
equivalent(link("fold-dead-anchor", main, folded, opts=("--strip-unused", "--keep-symbol", "A", "--fold-plan", plan)),
           link("fold-dead-anchor-ref", main, folded, opts=("--strip-unused", "--keep-symbol", "A")))
equivalent(link("fold-dead-donor", main, folded, opts=("--strip-unused", "--keep-symbol", "B", "--fold-plan", plan)),
           link("fold-dead-donor-ref", main, folded, opts=("--strip-unused", "--keep-symbol", "B")))
both = link("fold-live", main, folded, opts=("--strip-unused", "--keep-symbol", "A", "--keep-symbol", "B", "--fold-plan", plan))
both_map = dict(line.split() for line in both[1].read_text().splitlines())
assert both_map["A"] == both_map["B"] and "C" not in both_map

# Malformed metadata, unsupported layout expressions and marker syntax.
for name, code in [("unclosed", ".gcstart\n halt .\n"),
                   ("empty", ".gcstart\n.gcend\n"),
                   ("nested", ".gcstart\n.gcstart\n halt .\n.gcend\n"),
                   ("wrong-section", ".data\n.gcstart\n.word 0\n.gcend\n"),
                   ("alignment", ".gcstart\n.align 3\n halt .\n.gcend\n"),
                   ("difference", region("F: halt .\n") + region("G: .word G-F\n")),
                   ("displacement", region("F: halt .\n") + region("G: movei 1,G-1\n"))]:
    asm("bad-" + name, ".text\n" + code, fail=True)
bad = work / "bad-region.dobj"
raw = bytearray(tagged.read_bytes())
struct.pack_into("<Q", raw, len(raw) - 8, 0)  # Zero-length last region.
bad.write_bytes(raw)
link("invalid-region", bad, opts=("--strip-unused",), fail=True)

# Optional real compiler candidates. Their native driver flags are opt-in;
# avoid silently qualifying whatever compiler happens to be installed.
probe = """static int helper(int n) { return n+17; }
int dead(int n) { return helper(n)*3; }
int live(int n) { return n+1; }
int callback(int n) { return n-3; }
int (*volatile fp)(int) = callback;
int main(void) { return live(fp(12)); }
"""
startup = asm("compiler-start", ".text\n.entry START\n.globl __main,RESULT\n"
              "START: move 17,[-40,,stack-1]\n pushj 17,main\n"
              " movem 1,RESULT\n halt .\n__main: popj 17,\n"
              ".bss\nRESULT: .block 1\nstack: .block 40\n")
for compiler, env in (("gcc", "GCC_GC"), ("kcc", "KCC_GC")):
    if not os.environ.get(env):
        continue
    cmd = [os.environ[env]]
    if compiler == "gcc":
        if os.environ.get("GCC_GC_BUILD"):
            cmd += ["-B", os.environ["GCC_GC_BUILD"]]
        cmd += ["-std=gnu99", "-Os", "-march=pdp6", "-mcpu=pdp6", "-fno-inline"]
    else:
        cmd += ["-Pgnu99", "-O", "-x=pdp6", "-m=gas"]
    outputs = []
    for mode in ("normal", "regions"):
        name = compiler + "-" + mode
        source = work / (name + ".c")
        source.write_text(probe, encoding="ascii")
        subprocess.run(cmd + ["-S", "-f" + ("" if mode == "regions" else "no-") +
                              "function-sections", source.name], cwd=work, check=True)
        generated = source.with_suffix(".s").read_text(encoding="ascii")
        assert (".gcstart" in generated) == (mode == "regions"), (compiler, mode)
        outputs.append(asm(name, generated))
    # AAP treats low-core PC 020 as a stop sentinel, so use normal user
    # program memory for executable test fixtures.
    normal = link(compiler + "-baseline", startup, outputs[0], base="01000")
    equivalent(normal, link(compiler + "-no-strip", startup, outputs[1], base="01000"))
    stripped = link(compiler + "-strip", startup, outputs[1], opts=("--strip-unused",), base="01000")
    assert {"main", "live", "callback", "fp"} <= names(stripped), compiler
    assert "dead" not in names(stripped), compiler
    assert "stripped 2 TEXT regions" in stripped[2], (compiler, stripped[2])
    assert stripped[0].stat().st_size < normal[0].stat().st_size, compiler
    # Execute both fixed-base images on the existing PDP-6 batch backend.
    # The return value includes a call through the retained DATA pointer.
    if os.environ.get("AAP_GC"):
        for image, symbol_map, _ in (normal, stripped):
            addresses = dict(line.split() for line in symbol_map.read_text().splitlines())
            request = image.with_suffix(".batch")
            request.write_text("P10RUN_BATCH_V1\n%s\n1000\n1000\n10000\n%s\n" %
                               (image, addresses["RESULT"]), encoding="ascii")
            result = subprocess.run([os.environ["AAP_GC"], str(request)],
                                    capture_output=True, text=True, check=True)
            lines = result.stdout.splitlines()
            assert lines[0].startswith("P10RUN_STOP_V1 HALT "), result.stdout
            assert int(lines[1].split()[-1], 8) == 10, result.stdout
            checks += 1

print("PASS:", checks, "assembler, archive, linker and format operations", flush=True)
