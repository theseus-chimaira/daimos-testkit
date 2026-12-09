#!/usr/bin/env python3
"""Share best-effort diagnostic output without changing record routing."""
from pathlib import Path
import re
import shutil
import sys
src,dst=map(Path,sys.argv[1:3])
variant=sys.argv[3]
assert variant in ('line','parts')
shutil.copytree(src,dst,symlinks=True)
d=dst/'userland/dsh'
# Preserve the separate output calls even on failure. In particular,
# ordinary best-effort diagnostics are not converted to S6REC writes.
for name in ('dsh.c','dsh_exec.c','dsh_interactive.c'):
    p=d/name
    s=p.read_text()
    s,n=re.subn(r'\(void\)u_puts\(2,\s*("DSH: [^"]*")\);\s*\(void\)u_crlf\(2\);',
        r'dsh_diag_line_v235(\1);',s)
    if variant=='parts':
        s=s.replace('''                (void)u_puts(2,prefix);
                (void)dsh_s6_put(2,suffix);
                (void)u_crlf(2);''',
            '''                dsh_diag_parts_v235(prefix,suffix);''')
        s=s.replace('''        (void)u_puts(2, "DSH: PROFILE: ");
        (void)dsh_s6_put(2, path);
        (void)u_crlf(2);''',
            '''        dsh_diag_parts_v235("DSH: PROFILE: ",path);''')
    p.write_text(s)
p=d/'dsh.h'
s=p.read_text()
i=s.rindex('#endif')
s=s[:i]+('''void dsh_diag_line_v235(const char *);
''' if variant=='line' else '''void dsh_diag_parts_v235(const char *,const struct dsh_s6 *);
#define dsh_diag_line_v235(s) dsh_diag_parts_v235((s),0)
''')+s[i:]
p.write_text(s)
p=d/'dsh_s6.c'
s=p.read_text()
s+='''\n/* Best-effort terminal diagnostics: preserve the old write ordering
 * and always attempt CRLF, including after a failed text write. */
'''
if variant=='line':
    s+='''void
dsh_diag_line_v235(const char *s)
{
        (void)u_puts(2,s);
        (void)u_crlf(2);
}
'''
else:
    s+='''void
dsh_diag_parts_v235(const char *s,const struct dsh_s6 *suffix)
{
        (void)u_puts(2,s);
        if(suffix) (void)dsh_s6_put(2,suffix);
        (void)u_crlf(2);
}
'''
p.write_text(s)
