#!/usr/bin/env python3
"""V80: use native counted decimal conversion and bounded expansion indices."""
from pathlib import Path
import sys
src, out = map(Path, sys.argv[1:])
s=src.read_text()
a=s.index('static int\ndsh_append_uint(')
b=s.index('static const struct dsh_s6 *',a)
s=s[:a]+'''/* Use the common unsigned decimal formatter. Partial overflow still
 * appends the fitting prefix, through the existing record primitive. */
extern void u_uint_s6(kword_t *, kword_t);
static int
dsh_append_uint(struct dsh_s6 *out, unsigned int value)
{
        kword_t record[3];
        u_uint_s6(record, (kword_t)value);
        return dsh_s6_append_record(out, record);
}

'''+s[b:]
# Input count is a bounded record RH. All character positions fit a
# signed machine word, as do the output positions (<=64).
s=s.replace('unsigned int i;\n\n        dsh_s6_clear(&name);','int i;\n\n        dsh_s6_clear(&name);').replace('unsigned int first, unsigned int last)','int first, int last)')
s=s.replace('        unsigned int len;\n        unsigned int begin;\n        unsigned int first;\n        unsigned int i;\n        unsigned int last;\n        unsigned int n;', '        int len, begin, first, i, last;\n        unsigned int n;')
s=s.replace('len = DSH_RECORD_LEN(in);','len = (int)DSH_RECORD_LEN(in);').replace('for (n = begin; n < out->len; ++n)\n                                dsh_mask_set(out_quote_mask, n);','for (first = begin; first < (int)out->len; ++first)\n                                dsh_mask_set(out_quote_mask, first);')
with out.open('x') as f:f.write(s)
