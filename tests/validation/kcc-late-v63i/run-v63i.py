#!/usr/bin/env python3
"""Verify finalized KPCODEA blocks, local pair matching and output identity."""
import concurrent.futures
import importlib.util
import os
from pathlib import Path
import tempfile
import re
import subprocess

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "phase_harness", HERE.parent / "kcc-kopt-wide-v63a/run-v63a.py")
h = importlib.util.module_from_spec(spec)
spec.loader.exec_module(h)
h.WORK = Path(tempfile.mkdtemp(prefix="kcc-late-v63i.", dir=h.TMP))
W = h.WORK
EXPAND = os.environ.get("PACKED_EXPANSION", "1") == "1"
root = h.STUB.parent.parent.parent
regression = root / "tests/semantic/regression"
support = root / "support"
p10run = Path(os.environ["PDP10_PREFIX"]) / "bin/p10run"

def check_records():
    """Reject invalid record fields and incompatible stream versions."""
    sample = W / "case-001"
    seen = set()
    tested = 0
    for case in sorted(W.glob("case-*")):
        stream = case / "cand.kp"
        if not stream.exists():
            continue
        data = stream.read_bytes()
        assert data[:7] == b"KPCODEB"
        pos = 37
        while pos < len(data):
            kind = int.from_bytes(data[pos:pos+5], "big")
            n = int.from_bytes(data[pos+5:pos+10], "big")
            end = pos + 10 + n * 5
            assert end <= len(data)
            if kind == 25:
                words = [int.from_bytes(data[j:j+5], "big")
                         for j in range(pos+10, end, 5)]
                assert n == 8
                if words[0] not in seen:
                    seen.add(words[0])
                    invalid = [words[:7], [99, *words[1:]],
                               [words[0], 0, *words[2:]],
                               [*words[:3], words[1], *words[4:]]]
                    if words[0] == 3:
                        invalid.append([*words[:6], 9, words[7]])
                    if words[0] >= 4:
                        invalid.extend([words[:4] + [73] + words[5:],
                                        words[:5] + [99] + words[6:]])
                    for bad in invalid:
                        kp = W / ("malformed-%02d.kp" % tested)
                        kp.write_bytes(data[:pos] + h.wire_record(kind, bad)
                                       + data[end:])
                        h.run([W / "cand-opt", kp, "-R=" + str(kp.with_suffix(".s"))],
                              h.BASE, kp.with_suffix(".log"), fail=True)
                        tested += 1
            pos = end
        if seen == {1, 2, 3, 4, 5, 6}:
            break
    assert {1, 2, 3, 4, 5, 6} <= seen, seen
    for consumer, name in (("base-opt", "cand"), ("cand-opt", "base")):
        h.run([W / consumer, sample / (name + ".kp"),
               "-R=" + str(W / "incompatible.s")],
              h.BASE, W / (consumer + "-incompatible.log"), fail=True)
    print("PASS", tested, "malformed records; two incompatible versions", flush=True)


def check_blocks():
    data = (W / "case-001/cand.kp").read_bytes()
    pos = 37
    start = end = None
    while pos < len(data):
        kind = int.from_bytes(data[pos:pos+5], "big")
        n = int.from_bytes(data[pos+5:pos+10], "big")
        if kind == 5 and start is None:
            start = pos
        if kind == 7 and start is not None:
            end = pos
            break
        pos += 10 + 5*n
    assert start is not None and end is not None
    begin = h.wire_record(5, [])
    finish = h.wire_record(7, [])
    # Copy a canonical NOP record 65 times: the producer's native
    # ring has only 64 slots. No symbol definitions are required.
    nop = h.wire_record(6, [0] * 17)
    variants = [
        data[:end] + nop * 65 + data[end:],
        data[:start] + finish + data[start:],
        data[:start] + begin + data[start:],
        data[:end] + data[end+10:],
        data[:end] + h.wire_record(19, [0]) + data[end:],
        data[:start] + h.wire_record(5, [1]) + data[start+10:],
    ]
    for i, bad in enumerate(variants):
        kp = W / ("block-bad-%d.kp" % i)
        kp.write_bytes(bad)
        h.run([W / "cand-opt", kp, "-R=" + str(kp.with_suffix(".s"))],
              h.BASE, kp.with_suffix(".log"), fail=True)
    print("PASS", len(variants), "malformed block streams", flush=True)


def main():
    print("evidence:", W, flush=True)
    h.run(["cc", "-std=c99", "-DHOST_DAIMOS=1", "-DHOST_UNIX=0",
           "-DKCC_PHASE_OPT=1", "-I" + str(h.CAND),
           HERE / "pairs-v63i.c", "-o", W / "pairs"],
          h.CAND, W / "pairs-build.log")
    h.run([W / "pairs"], h.CAND, W / "pairs.log")
    print((W / "pairs.log").read_text(), end="", flush=True)
    jobs = [("cpp", h.BASE, "cpp"), ("parse", h.BASE, "parse"),
            ("base-gen", h.BASE, "gen"), ("base-opt", h.BASE, "opt"),
            ("cand-gen", h.CAND, "gen"), ("cand-opt", h.CAND, "opt")]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        list(pool.map(h.build, jobs))
    patterns = ("*packed*.c", "*bitfield*.c", "gcc-exact32*.c",
                "kcc-wide-field-boundaries*.c", "pdp10-wide-union*.c")
    # Use tracked fixtures only; the working testkit may have unrelated
    # uncommitted experiments that are not part of this baseline.
    tracked = set(subprocess.check_output(["git", "-C", str(root),
        "ls-files", "tests/semantic/regression"], text=True).splitlines())
    fixtures = [HERE.parent / "kcc-packed-v63d" / name for name in ("fixture-v63d.c", "abi-v63d.c")] + [HERE.parent / "kcc-packed-v63e/scalar-v63e.c"] + sorted(set(
        p for pattern in patterns for p in regression.glob(pattern)
        if str(p.relative_to(root)) in tracked))
    count = same = guests = rejected = 0
    existing_failures = []
    sizes = [0, 0]
    instructions = [0, 0]
    for target in ("pdp6", "ki10"):
        sources = fixtures + sorted(h.BASE.glob("*.c")) if target == "pdp6" else fixtures
        for src in sources:
            for mode in ("-O", "-n"):
                d = W / ("case-%03d" % (count + rejected + 1))
                d.mkdir()
                kpt, kir = d / "x.kpt", d / "x.kir"
                common = ["-Pgnu99", mode, "-x=" + target, "-m=gas",
                          "-DHOST_DAIMOS=1", "-DHOST_UNIX=0",
                          "-Iself/include/", "-Hself/include/",
                          "-I" + str(support / "common"),
                          "-I" + str(support / "include")]
                source = src
                if len(str(src)) > 102:
                    source = d / "source.c"
                    source.write_bytes(src.read_bytes())
                    common.append("-I" + str(src.parent))
                with kpt.open("wb") as stream:
                    h.run([W / "cpp", *common, source], h.BASE,
                          d / "cpp.log", stdout=stream)
                parse = [W / "parse", "-Pgnu99", mode, "-x=" + target,
                         "-m=gas", "-S", kpt, "-o", kir]
                if src.name in ("gcc-packed-pointer-continuous-v60c.c",
                                "pdp10-packed-unaligned-complex-v1.c"):
                    h.run(parse, h.BASE, d / "parse.log", fail=True)
                    reason = ("GNU packed currently supports integers" if
                              src.name.startswith("gcc-packed-pointer") else
                              'Undefined identifier: "__real__"')
                    assert reason in (d / "parse.log").read_text()
                    rejected += 1
                    print("existing parser rejection", src.name, target, mode, flush=True)
                    continue
                h.run(parse, h.BASE, d / "parse.log")
                for idx, version in enumerate(("base", "cand")):
                    kp, asm = d / (version + ".kp"), d / (version + ".s")
                    gen = [W / (version + "-gen")]
                    if mode == "-n":
                        gen.append("-n")
                    h.run(gen + [kir, "-R=" + str(kp)], h.BASE, d / (version + "-gen.log"))
                    h.run([W / (version + "-opt"), kp, "-R=" + str(asm)],
                          h.BASE, d / (version + "-opt.log"))
                    sizes[idx] += kp.stat().st_size
                    instructions[idx] += len(re.findall(r"^\s+[A-Za-z][A-Za-z0-9]*\s", asm.read_text(), re.M))
                identical = (d / "base.s").read_bytes() == (d / "cand.s").read_bytes()
                if not EXPAND or mode == "-n":
                    assert identical, d
                # Non-packed compiler translation units must remain identical.
                if src.parent == h.BASE and mode == "-n":
                    assert identical, (src, d)
                same += identical
                count += 1
                print("case", count, "identity" if identical else "changed",
                      src.name, target, mode, flush=True)
                # Execute both focused fixtures and changed existing
                # standalone semantic fixtures on PDP-6.
                if target == "pdp6" and (src in fixtures[:3] or
                        (src in fixtures and not identical)):
                    for version in ("base", "cand"):
                        asm = d / (version + ".s")
                        # Fixtures defining their own exit cell use the
                        # corresponding startup rather than a second cell.
                        if re.search(r"^__test_exit:", asm.read_text(), re.M):
                            crt = root / "misc/kcc-regression/semantic-crt0.s"
                        else:
                            crt = support / "crt0-upstream-v1.s"
                        args = [p10run, "--machine", "pdp6", "--mode", "deposit",
                                "--exec-mode", "step", "--step-limit", "3000000",
                                "--timeout", "35", "--workdir", d / ("guest-" + version),
                                "--name", "packed-v63e-" + version + mode[1:],
                                "--expect", "__test_exit=0", crt, asm,
                                support / "exit-v1.s", support / "abort-v1.s"]
                        log = d / (version + "-guest.log")
                        with log.open("wb") as out:
                            result = subprocess.run([str(x) for x in args],
                                cwd=h.BASE, stdout=out, stderr=out)
                        if version == "base":
                            baseline_rc = result.returncode
                            if src in fixtures[:3]:
                                assert baseline_rc == 0, ("baseline fixture failure", src, d)
                        elif src in fixtures[:3] or baseline_rc == 0:
                            assert result.returncode == 0, (src, log)
                        elif result.returncode:
                            existing_failures.append((src.name, mode, str(d)))
                            print("baseline and candidate guest failure", src.name, mode, d, flush=True)
                        if result.returncode == 0:
                            guests += 1
    if EXPAND:
        check_records()
        check_blocks()
    print("PASS", count, "pairs;", same, "identity;", guests, "guest runs;",
          "KPCODE bytes", sizes, "assembly instruction lines", instructions,
          "parser rejections", rejected, "pre-existing guest failures", existing_failures, flush=True)

if __name__ == "__main__":
    main()
