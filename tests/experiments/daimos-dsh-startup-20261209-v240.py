#!/usr/bin/env python3
"""Compare startup initialization and packed option recognition on V239."""
from pathlib import Path
import shutil, sys
src, dst = map(Path, sys.argv[1:3])
variant = sys.argv[3]
assert variant in ('zero', 'packed', 'both', 'memset')
shutil.copytree(src, dst, symlinks=True)
p = dst / 'userland/dsh/dsh_init.c'
s = p.read_text()
if variant in ('zero', 'both'):
    a = s.index('        for (i = 0U; i < DSH_MAX_VARS; ++i)')
    b = s.index('        if (argc > 0 && argv != 0)', a)
    s = s[:a] + '''        /* State owns no live allocations at its one-time initialization.
         * Let the compiler select the native aggregate clear sequence. */
        *st = (struct dsh_state){0};
        st->arg0 = &st->identity;
''' + s[b:]
if variant == 'memset':
    a = s.index('        for (i = 0U; i < DSH_MAX_VARS; ++i)')
    b = s.index('        if (argc > 0 && argv != 0)', a)
    s = s[:a] + """        /* A fresh native state has no live allocations. Clear it directly
         * rather than materializing an aggregate on the user stack. */
        __builtin_memset(st, 0, sizeof(*st));
        st->arg0 = &st->identity;
""" + s[b:]
if variant in ('packed', 'both'):
    # Compare only the significant SIXBIT bits, as dsh_s6_eq_text does.
    # Reuse the existing packed equality routine, including its tail mask.
    names = ('-P140', '-IR-V62', '-L', '-C', '-S')
    defs = []
    for i, name in enumerate(names):
        words = []
        for off in range(0, len(name), 6):
            v = 0
            for c in name[off:off+6].ljust(6): v = (v << 6) | (ord(c)-32)
            words.append('0%012oUL' % v)
        defs.append('static const kword_t start_opt_%d_v240[]={%dUL,%s};' % (i, len(name), ','.join(words)))
        old = 'dsh_s6_eq_text(&plan->path, "%s")' % name
        assert old in s
        s = s.replace(old, 'dsh_s6_equal_record(&plan->path,start_opt_%d_v240)' % i)
    a = s.index('int\ndsh_start_classify(')
    s = s[:a] + '\n'.join(defs) + '\n\n' + s[a:]
    # Determine -S only once, without changing option precedence.
    old = '''                } else if (dsh_s6_equal_record(&plan->path,start_opt_3_v240) ||
                    dsh_s6_equal_record(&plan->path,start_opt_4_v240)) {
                        plan->mode = dsh_s6_equal_record(&plan->path,start_opt_4_v240) ?
                            DSH_START_CAPTURE : DSH_START_COMMAND;'''
    new = '''                } else if ((plan->mode = dsh_s6_equal_record(&plan->path,
                    start_opt_4_v240) ? DSH_START_CAPTURE : DSH_START_COMMAND)
                    == DSH_START_CAPTURE ||
                    dsh_s6_equal_record(&plan->path,start_opt_3_v240)) {'''
    assert old in s
    s = s.replace(old, new)
p.write_text(s)
