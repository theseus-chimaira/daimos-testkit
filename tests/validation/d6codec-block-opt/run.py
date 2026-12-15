#!/usr/bin/env python3
"""Shared historical block decoder acceptance; retain each ABI/contract."""
import argparse
import importlib.util
import os
from pathlib import Path
import subprocess
import sys

from variants import ROOT, VARIANTS, sources

VALIDATION = ROOT / "tests/validation"
CRT = VALIDATION / "daimos-test-crt0.s"
STACK_CRT = VALIDATION / "d6codec-native-v051/crt_stack_v051.s"
REPRESENTATIVES = ("kcore", "d6fs-mres", "monitorfs-mres", "swap-mres", "tape-mres")
VALID_CASES = ("normal_verify", "zeros_verify", "literal_verify", "overlap_verify",
               "worst_verify", "normal_refill", "literal_refill", "overlap_refill")


def generate(boot, work):
    for script, args in (
        ("d6codec-block-v1421/generate-v1421.py", (boot, work / "fixtures")),
        ("d6codec-compare-v1422/generate-errors-v1422.py", (work / "errors",)),
    ):
        subprocess.run([sys.executable, "-B", str(VALIDATION / script),
                        *map(str, args)], check=True)


def native(prefix, work, name, fixture, variant, stack=False, timeout=45):
    adapter, engine = sources(variant)
    argv = [str(prefix / "bin/p10run"), "--machine", "pdp6", "--mode", "deposit",
            "--exec-mode", "go", "--start", "1000", "--timeout", str(timeout),
            "--workdir", str(work), "--name", name, "--expect", "__test_exit=0"]
    if stack:
        argv.extend(("--examine", "__v051_first_changed"))
    argv.extend(map(str, (STACK_CRT if stack else CRT, fixture, adapter, engine)))
    subprocess.run(argv, check=True, timeout=timeout + 35)


def components(prefix, work, variant):
    """The old eight valid, ten malformed and one stack-canary cases."""
    target = work / variant
    target.mkdir(parents=True, exist_ok=True)
    tag = VARIANTS[variant]
    for name in VALID_CASES:
        fixture = target / (name + ".s")
        fixture.write_text((work / "fixtures" / (name + "_v1421.s")).read_text()
                           .replace("v1421", tag))
        native(prefix, target / ("pass-" + name), name, fixture, variant)
    errors = sorted((work / "errors").glob("block_*_v1422.s"))
    assert len(errors) == 10, len(errors)
    checked = 0
    for case in errors:
        name = case.name.removesuffix("_v1422.s")
        # Only the trusted-geometry variant delegates source/output
        # disjointness to KCORE/MM. All malformed stream tests remain.
        if variant == "trusted_geometry" and name == "block_overlap_buffer":
            continue
        fixture = target / (name + ".s")
        fixture.write_text(case.read_text().replace("v1421", tag))
        native(prefix, target / ("fail-" + name), name, fixture, variant)
        checked += 1
    native(prefix, target / "stack", "stack", target / "normal_verify.s", variant,
           stack=True)
    print("COMPONENT_PASS", variant, len(VALID_CASES), checked, 1, flush=True)


def full_dxr(prefix, boot, work, variant, names=REPRESENTATIVES):
    """Use the existing host encoder and exact-word native DXR emitter."""
    source = VALIDATION / "d6codec-compare-v1422/run-full-dxr-v1422.py"
    spec = importlib.util.spec_from_file_location("full_dxr_reference", source)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    target = work / variant / "full"
    target.mkdir(parents=True, exist_ok=True)
    for name in names:
        raw = list(module.grouped.dxr.load(boot / (name + ".dxr")))
        encoded = module.block.encode(raw)
        if module.block.decode(encoded, len(raw)) != raw:
            raise ValueError("host decode failure: " + name)
        fixture = target / (name + ".s")
        module.grouped.emit(fixture, raw, encoded, True, (), version=VARIANTS[variant])
        native(prefix, target / ("native-" + name), name, fixture, variant, timeout=50)
        print("FULL_DXR_PASS", variant, name, len(raw), len(encoded), flush=True)


def object_sizes(prefix, work, variant):
    for name, source in zip(("vfs", "core"), sources(variant)):
        obj = work / variant / (name + ".dobj")
        subprocess.run([str(prefix / "bin/das"), "-F", "-C", "-O", str(obj),
                        str(source)], check=True)
        subprocess.run([str(prefix / "bin/pdp10-dec-none-objdump"), "-h", str(obj)],
                       check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--boot", type=Path, required=True)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--prefix", type=Path, default=Path(os.environ.get(
        "PDP10_PREFIX", str(Path.home() / "cross"))))
    parser.add_argument("--variant", choices=VARIANTS, action="append",
                        help="repeat to select variants; default is all seven")
    args = parser.parse_args()
    # Full acceptance still requires all five original DXR representatives.
    for name in REPRESENTATIVES:
        if not (args.boot / (name + ".dxr")).is_file():
            parser.error("missing DXR: " + name)
    generate(args.boot, args.work)
    for variant in args.variant or VARIANTS:
        components(args.prefix, args.work, variant)
        full_dxr(args.prefix, args.boot, args.work, variant)
        object_sizes(args.prefix, args.work, variant)
        print("PASS", variant, "native component and five full DXRs", flush=True)


if __name__ == "__main__":
    main()
