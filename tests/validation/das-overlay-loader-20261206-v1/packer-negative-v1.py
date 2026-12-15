#!/usr/bin/env python3
"""Reject overlay images and final resident changes outside the v1 contract."""
import argparse
from pathlib import Path
import struct
import subprocess
import sys


def expect_fail(command, log):
    p = subprocess.run(command, capture_output=True, text=True)
    log.write_text(p.stdout + p.stderr)
    if p.returncode == 0:
        raise RuntimeError("negative packer control accepted: " + log.name)
    print("PASS", log.stem)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("work", "das-root", "prefix"):
        p.add_argument("--" + name, type=Path, required=True)
    a = p.parse_args()
    w = a.work
    n = w / "negative-v1"
    n.mkdir()
    tool = [str(a.prefix / "bin/ovlpack"), "--manifest-symbol", "das_overlay_manifest", "--window-symbol", "das_overlay_window"]
    common = ["--resident-map", str(w / "resident-pre.map"),
              "--resident-image", str(w / "resident-pre.dxr"),
              "--capacity", "7168", "--dlink", str(a.prefix / "bin/dlink")]
    prefix = ".text\n.entry bad_v1\nbad_v1: POPJ 17,\n"
    for name, body in (("data", prefix + ".data\n.word 1\n"),
                       ("bss", prefix + ".bss\n.block 1\n"),
                       ("too-large", prefix + ".block 0o16000\n")):
        source = n / (name + ".s")
        obj = n / (name + ".dobj")
        source.write_text(body, encoding="ascii")
        subprocess.run([str(a.prefix / "bin/das"), "-C", "-O", str(obj),
                        str(source)], check=True)
        expect_fail(tool + common + ["--out", str(n / name),
                    str(w / "overlay-a-v1.dobj"), str(w / "overlay-b-v1.dobj"),
                    str(obj)], n / (name + ".log"))
    original = w / "resident-v1.dxr"
    modified = n / "resident-modified.dxr"
    raw = bytearray(original.read_bytes())
    raw[3*8] ^= 1
    modified.write_bytes(raw)
    verify = ["--verify-bundle", str(w / "bundle-v1/DOVL"),
              "--resident-map", str(w / "resident-pre.map"),
              "--resident-image", str(w / "resident-pre.dxr"),
              "--final-map", str(w / "resident-v1.map")]
    expect_fail(tool + verify + ["--final-image", str(modified)],
                n / "changed-resident-code.log")
    changed_map = n / "resident-moved.map"
    changed_map.write_text((w / "resident-v1.map").read_text()
                           .replace("_start                           000020",
                                    "_start                           000021"))
    if changed_map.read_bytes() == (w / "resident-v1.map").read_bytes():
        raise RuntimeError("map negative control did not change")
    expect_fail(tool + verify[:-2] + ["--final-map", str(changed_map),
                "--final-image", str(original)], n / "moved-resident-map.log")
    broken = n / "corrupt-bundle"
    raw = bytearray((w / "bundle-v1/DOVL").read_bytes())
    raw[-8] ^= 1
    broken.write_bytes(raw)
    expect_fail(tool + ["--verify-bundle", str(broken)] + verify[2:] +
                ["--final-image", str(original)], n / "bad-bundle-checksum.log")
    # Neither retired format identity is accepted by the canonical packer.
    for suffix, magic in (("01", 0o445766542021), ("02", 0o445766542022)):
        legacy = n / ("legacy-magic-" + suffix)
        raw = bytearray((w / "bundle-v1/DOVL").read_bytes())
        struct.pack_into("<Q", raw, 0, magic)
        legacy.write_bytes(raw)
        expect_fail(tool + ["--verify-bundle", str(legacy)] + verify[2:] +
                    ["--final-image", str(original)], n / ("retired-magic-" + suffix + ".log"))
    print("PASS: eight packer negative controls")


if __name__ == "__main__":
    main()
