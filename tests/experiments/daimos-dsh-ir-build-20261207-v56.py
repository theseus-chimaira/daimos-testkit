#!/usr/bin/env python3
"""Create a private V54 executor with the experimental IR path.
No production file is modified. Old trees and the lowering coexist
only until a supported body has been lowered successfully.
"""
from pathlib import Path
import sys

repo, out = map(Path, sys.argv[1:])
here = Path(__file__).resolve().parent
s = (repo / 'userland/dsh/dsh_exec.c').read_text()
codec = (here / 'daimos-dsh-ir-20261207-v55.c').read_text()
# Local trusted input: no wire validator needed. The future worker
# must independently validate untrusted input before execution.
codec = codec[:codec.index('struct ir55_reader')]
codec = codec.replace('int\nir55_encode(', 'static int\nir55_encode(')
header = (here / 'daimos-dsh-ir-20261207-v55.h').read_text()
header = header[:header.index('int ir55_encode(')] + '#endif\n'
codec = codec.replace('#include "daimos-dsh-ir-20261207-v55.h"', header)
pos = s.index('static int\ndsh_script_execute(')
s = s[:pos] + codec + '\n' + (here / 'daimos-dsh-ir-execution-20261207-v56.inc').read_text() + '\n' + s[pos:]
needle = '''        if (rc == DSH_OK) {
                /* Reclaim dead syntax'''
assert s.count(needle) == 1
s = s.replace(needle, '''        if (rc == DSH_OK && ir56_supported(arena, used)) {
                kword_t *body;
                int words;

                words = ir55_encode(arena, used, root, 0, IR55_MAX_WORDS);
                body = words > 0 ? dsh_heap_alloc((unsigned int)words) : 0;
                if (body == 0 || ir55_encode(arena, used, root, body,
                    (unsigned int)words) != words) {
                        dsh_heap_free(body);
                        dsh_heap_free((kword_t *)arena);
                        dsh_heap_free((kword_t *)tokens);
                        return DSH_E_OVERFLOW;
                }
                dsh_heap_free((kword_t *)arena);
                dsh_heap_free((kword_t *)tokens);
                dsh_nodes_active = base + used;
                saved_workspace = dsh_script_workspace;
                dsh_script_workspace = script;
                *status = ir56_exec(st, body, 1U);
                dsh_script_workspace = saved_workspace;
                dsh_nodes_active = base;
                dsh_heap_free(body);
                return DSH_OK;
        }
        if (rc == DSH_OK) {
                /* Reclaim dead syntax''')
with out.open('x') as f:
    f.write(s)
