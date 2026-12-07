#!/usr/bin/env python3
"""Replace V70's duplicate numeric loops with the native libc parser."""
from pathlib import Path
import sys
src, out = map(Path, sys.argv[1:])
s = src.read_text()
a = s.index('static int\ndsh_parse_octal(')
b = s.index('static int\ndsh_builtin_source(', a)
s = s[:a] + '''static int
dsh_parse_octal(const struct dsh_s6 *s, unsigned int *vp)
{
        int v;
        if (s->len > 3U)
                return -1;
        v = u_s6_uint(s->words, s->len, 0U, 8U, 0777U);
        if (v < 0)
                return -1;
        *vp = (unsigned int)v;
        return 0;
}

static int
dsh_parse_uint(const struct dsh_s6 *s, unsigned int first, unsigned int *vp)
{
        int v;
        /* Preserve the former prefix guard, including the final digit. */
        v = u_s6_uint(s->words, s->len, first, 10U, 077777U * 10U + 9U);
        if (v < 0)
                return -1;
        *vp = (unsigned int)v;
        return 0;
}

''' + s[b:]
with out.open('x') as f:
    f.write(s)
