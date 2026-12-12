#!/usr/bin/env python3
"""Extend the existing V245 pressure probes with three nested calls.

Usage: daimos-dsh-combined-depth-20261211-v323.py V245_PROBES OUTPUT
The original V245 fixture payload files and harness remain unchanged.
"""
from pathlib import Path
import sys

source, output = map(Path, sys.argv[1:])
assert not output.exists()
s = source.read_text()
a = "probe v245-function\ncommand DEF F DO ECHO N:$# DONE\nend"
b = """probe v323-function-h
command DEF H DO ECHO DEEP:$# DONE
end
probe v323-function-g
command DEF G DO H $1 DONE
end
probe v323-function-f
command DEF F DO ECHO N:$#; G $1 DONE
end"""
assert s.count(a) == 1
s = s.replace(a, b, 1)
a = "line ^N:23$\nline ^RC:0$"
assert s.count(a) == 1
s = s.replace(a, "line ^N:23$\nline ^DEEP:1$\nline ^RC:0$", 1)
output.write_text(s)
