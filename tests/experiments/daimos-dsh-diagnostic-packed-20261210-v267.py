#!/usr/bin/env python3
"""Use existing SIXBIT join for complete redirected diagnostics."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);shutil.copytree(src,dst,symlinks=True)
p=dst/'userland/dsh/dsh_exec.c';s=p.read_text()
names=['GETOPTS: UNKNOWN OPTION: ','GETOPTS: MISSING ARGUMENT: ','DSH: NOT FOUND: ']
for i,t in enumerate(names):
    n='dsh_diag_v267_'+str(i)
    payload=[sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(t[k:k+6])) for k in range(0,len(t),6)]
    decl='static const kword_t '+n+'[]={'+','.join('0%oUL'%x for x in [len(t)]+payload)+'};\n'
    assert s.count('"'+t+'"')==1
    s=s.replace('"'+t+'"',n)
    a=s.index('static void\ndsh_diagnostic(');s=s[:a]+decl+s[a:]
a=s.index('static void\ndsh_diagnostic(');b=s.index('\n}',a)+2
s=s[:a]+'''static void
dsh_diagnostic(const kword_t *prefix,const struct dsh_s6 *suffix)
{
        kword_t rec[1U+(DSH_S6_MAX_CHARS+32U+5U)/6U];
        unsigned int n=(unsigned int)prefix[0]+suffix->len;
        if(dsys_isatty(2)>=0) {
                (void)u_put_s6(2,prefix);
                (void)dsh_s6_put(2,suffix);
                (void)u_crlf(2);
                return;
        }
        (void)u_text_sink_flush();
        (void)u_s6_join(rec+1U,prefix+1U,(unsigned int)prefix[0]-1U,
            0U,suffix->words,suffix->len);
        /* The native counted source may have unused nonzero tail bits.
         * Canonicalize the last output word as in the old formatter. */
        if(n%6U) {
                unsigned int shift=(6U-n%6U)*6U;
                rec[1U+n/6U]=(rec[1U+n/6U]>>shift)<<shift;
        }
        rec[0]=(1UL<<30U)|n;
        (void)u_write_words_all(2,rec,1U+(n+5U)/6U);
}'''+s[b:];p.write_text(s)
p=dst/'userland/Makefile';s=p.read_text();old='libc/s6_uint-v1.s libc/s6_slice-v1.s libc/s6_find-v1.s';assert s.count(old)==1;p.write_text(s.replace(old,old+' libc/s6_join-v1.s'))
