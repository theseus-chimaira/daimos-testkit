#!/usr/bin/env python3
"""Generate the existing precommit negative controls for isolated native tests."""
from pathlib import Path
import sys


def replace_once(source, old, new):
    if source.count(old) != 1:
        raise ValueError("Production transaction anchor changed")
    return source.replace(old, new, 1)


def main():
    drop, service, out_drop, out_service = map(Path, sys.argv[1:5])
    kind = sys.argv[5]
    source = drop.read_text(encoding="ascii")
    source = replace_once(source,
        "        if (mm_unpin(source) != MM_OK)\n"
        "                rc = MM_ERR_BUSY;\nresident_done:",
        "        /* Test-only: omit cleanup of the refused rebase pin. */\n"
        "resident_done:")
    out_drop.write_text(source, encoding="ascii")
    source = service.read_text(encoding="ascii")
    old = "        if (ok)\n                PROC_CLEAR_TRANSITION(p);"
    if kind == "transition":
        new = ("        if (ok && mode != PROC_STORAGE_RESIDENT)\n"
               "                PROC_CLEAR_TRANSITION(p);")
    elif kind == "apr":
        new = ("        if (ok) {\n"
               "                if (mode == PROC_STORAGE_RESIDENT)\n"
               "                        VM_PDP6_SET_BASE(p, 0UL);\n"
               "                PROC_CLEAR_TRANSITION(p);\n        }")
    else:
        raise ValueError("Unknown control: " + kind)
    out_service.write_text(replace_once(source, old, new), encoding="ascii")


if __name__ == "__main__":
    main()
