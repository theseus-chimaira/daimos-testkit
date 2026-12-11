#!/usr/bin/env python3
"""Emit immutable native RUN data for the one-service INIT experiment."""
import argparse
from pathlib import Path


def sixbit(s):
    out = 0
    for ch in s.ljust(6):
        out = (out << 6) | (ord(ch) - 32)
    return out


def record(s):
    return [len(s)] + [sixbit(s[i:i+6]) for i in range(0, len(s), 6)]


def emit_record(s):
    for word in record(s):
        print(f"        .word   0{word:012o}")


def run(label, path, tty=None):
    print(f"{label}:")
    # MOUNTALL main(void) consumes no arguments. LOGIN retains the
    # established argv[0] path and argv[1] terminal number.
    print(f"        ; RUN {path}, fd 0..2")
    body = record(path)
    argc = 0
    if tty is not None:
        print(f"        ; argv[0] = {path}, argv[1] = {tty}")
        body += record(path) + record(str(tty))
        argc = 2
    words = [((2 << 18) | (6 + len(body) + 3)), 0, 0, 3, argc, 0]
    words += body + [0, (1 << 18) | 1, (2 << 18) | 2]
    for word in words:
        print(f"        .word   0{word:012o}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inittab", type=Path)
    args = parser.parse_args()
    records = [s.strip() for s in args.inittab.read_text(encoding="ascii").splitlines()
               if s.strip() and not s.lstrip().startswith("#")]
    if len(records) != 1:
        parser.error("this experiment requires exactly one service")
    fields = records[0].split(":")
    if len(fields) == 3:
        fields.append("NATIVE")
    if len(fields) != 4 or fields[1] != "RESPWN" or fields[3] != "NATIVE":
        parser.error("one RESPWN/NATIVE service required")
    tty = int(fields[0])
    path = fields[2]
    if not 0 <= tty <= 20 or not path or len(path) > 102 or any(
            not 32 <= ord(ch) <= 95 for ch in path):
        parser.error("invalid native service")
    print("        .text")
    for sym in ("init_mount_run_v6", "init_service_run_v6", "init_tty_path_v6"):
        print(f"        .globl {sym}")
    run("init_mount_run_v6", "/SYSTEM/EXEC/MOUNTALL")
    run("init_service_run_v6", path, tty)
    print("init_tty_path_v6:")
    emit_record("/DEV/CTY0" if tty == 0 else "/DEV/DCS0" if tty <= 16 else "/DEV/GE0")


if __name__ == "__main__":
    main()
