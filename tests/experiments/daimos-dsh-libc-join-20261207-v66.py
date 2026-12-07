#!/usr/bin/env python3
"""Use the generic libc SIXBIT operation in the experimental V64 shell.
Only the DSH-specific validation/framing remains in C here.
"""
from pathlib import Path
import sys
src,out=map(Path,sys.argv[1:])
s=src.read_text()
a=s.index('static int\ndsh_append_env_record(')
b=s.index('static int\ndsh_build_run(',a)
s=s[:a]+'''static int
dsh_append_env_record(kword_t *block, unsigned int limit, unsigned int *used,
    const struct dsh_var *var)
{
        unsigned int nl, vl, len, words;
        const kword_t *src;

        nl = (unsigned int)((var->meta >> DSH_VAR_NAME_SHIFT) &
            DSH_VAR_LENGTH_MASK);
        vl = (unsigned int)((var->meta >> DSH_VAR_VALUE_SHIFT) &
            DSH_VAR_LENGTH_MASK);
        len = nl + 1U + vl;
        src = DSH_VAR_PAYLOAD(var);
        if (nl > DSH_S6_MAX_CHARS || vl > DSH_S6_MAX_CHARS ||
            len > SYS_RUN_ARG_MAX_CHARS ||
            len > (U_ARG_WORDS - 1U) * 6U || !src)
                return -1;
        words = (unsigned int)(((int)len + 5) / 6);
        if (*used + 1U + words > DSH_RUN_WORDS)
                return -1;
        if (*used + 1U + words <= limit) {
                block[*used] = len;
                (void)u_s6_join(block + *used + 1U, src, nl,
                    '=' - 040, src + ((int)nl + 5) / 6, vl);
        }
        *used += 1U + words;
        return 0;
}

'''+s[b:]
assert 'u_s6_join(' in s
with out.open('x') as f:f.write(s)
