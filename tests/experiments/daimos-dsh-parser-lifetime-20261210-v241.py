#!/usr/bin/env python3
"""Compare parser body trimming and cache lifetime on V240."""
from pathlib import Path
import shutil, sys
src, dst = map(Path, sys.argv[1:3])
variant = sys.argv[3]
assert variant in ('trim', 'release', 'both')
shutil.copytree(src, dst, symlinks=True)
p = dst / 'userland/dsh/dsh_exec.c'
s = p.read_text()
if variant in ('trim', 'both'):
    old = '        body=script->tokens;\n        script->tokens=0;'
    assert s.count(old) == 1
    s = s.replace(old, '''        body=script->tokens;
        /* The complete postfix root is last; parser growth slack is dead. */
        dsh_heap_trim(body,root+1U);
        script->tokens=0;''')
if variant in ('release', 'both'):
    old = '        dsh_script_init(script);\n        script->tokens=body;\n        return DSH_OK;'
    assert s.count(old) == 1
    s = s.replace(old, '''        dsh_script_init(script);
        /* No body references survive evaluation; do not pin a cache
         * between distinct input units. Nested SOURCE owns its own body. */
        dsh_heap_free(body);
        return DSH_OK;''')
p.write_text(s)
