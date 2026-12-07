"""Test actual staged decoder code against frozen pre-change policy."""
from pathlib import Path
import subprocess
import sys
import os
src=Path(sys.argv[1]).read_text()
w=Path(sys.argv[2])
w.mkdir()
a=src.index("static const das_word_t das_op_family_v18[]")
b=src.index("\n#endif",src.index("static int lookup_op_key5",a))
code=src[a:b]
rows=[(n,int(v,8)) for n,v in (l.split() for l in
    (Path(__file__).parent/"oracle-v17.tsv").read_text().splitlines())]
def key(n):
    k=0
    for ch in n:k=k*32+ord(ch)-64
    return k
# Exact keys plus near misses. Include every suffix, not only
# supported suffixes, and prefixes of all accepted names.
expected=dict(rows)
cases=set(expected)
for n in expected:
    cases.update(n[:i] for i in range(len(n)))
    for i in range(len(n)):
        cases.update(n[:i]+c+n[i+1:] for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    for suffix in "ABCDEFGHIJKLMNOPQRSTUVWXYZ":
        cases.add(n+suffix)
        cases.update(n+suffix+c for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
cases={n for n in cases if len(n)<=6}
# Add packed keys with alias-only digit values and malformed bytes.
extra=[0,27,28,31, (key("ADD")<<5)|27, (key("MOVE")<<5)|28]
data=[(key(n),expected.get(n,-1)) for n in sorted(cases)]
data += [(n,-1) for n in extra]
# The independent expected table is fixed; do not generate it from
# the decoder under test. Drive the real C function, not a reimplementation.
(w/"decoder.c").write_text("#include <stdint.h>\n#include <stdio.h>\ntypedef uint64_t das_word_t;\n#define DAS_W(x) ((das_word_t)(x))\n"+code+"""
int main(void)
{
    unsigned long long m;
    int want,flag,op,actual;
    unsigned long count=0;
    while(scanf("%llo %d",&m,&want)==2) {
        flag=-1;
        op=lookup_op_key5((das_word_t)m,&flag);
        actual=op<0 ? -1 : op|(flag?512:0);
        if(actual!=want || (op<0 && flag!=0) ||
            lookup_op_key5((das_word_t)m,0)!=op) {
            fprintf(stderr,"key %llo got %d expected %d\\n",m,actual,want);
            return 1;
        }
        ++count;
    }
    printf("%lu exact key comparisons PASS\\n",count);
    return 0;
}
""")
(w/"keys.tsv").write_text("".join("%o %d\n"%(k,v) for k,v in data))
subprocess.run([os.environ.get("HOST_CC","cc"),"-std=c99","-O2",
    "-Wall","-Wextra","-o",str(w/"decoder"),str(w/"decoder.c")],check=True)
with (w/"keys.tsv").open() as f:
    subprocess.run([str(w/"decoder")],stdin=f,check=True)
