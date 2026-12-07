"""Check actual native layout vocabulary and case handling."""
from pathlib import Path
import os
import subprocess
import sys
src=Path(sys.argv[1]).read_text()
w=Path(sys.argv[2]);w.mkdir()
a=src.index("static const das_word_t das_op_family_v18[]")
b=src.index("\n#endif",src.index("static int lookup_op_key5",a))
code=src[a:b]
def fn(name):
    a=src.index(name)
    return src[a:src.index("\n}",a)+2]
code+="\n"+fn("static das_word_t mnemonic_key(")
code+="\n#define mnemonic_key5(s) mnemonic_key((s),5U)\n"
code+="\n"+fn("static int lookup_fixed_ac_alias(")
code+="\n"+fn("static int opcode_name_known(")
names={l.split()[0] for l in
    (Path(__file__).parent/"oracle-v17.tsv").read_text().splitlines()}
# Existing separate fixed-AC and I/O dispatch vocabulary.
names.update("""PORTAL JRSTF XJRSTF XJEN XPCW JEN SFM XJRST JFOV JOV
CLRSCH RDUBR CLRPT WRUBR WREBR RDEBR RDSPB RDCSB RDPUR RDCSTM
RDTIME RDINT RDHSB SPM WRSPB WRCSB WRPUR WRCSTM WRTIME WRINT
WRHSB LPMR JCRY JCRY0 JCRY1 BLKI DATAI BLKO DATAO CONO CONI
CONSZ CONSO""".split())
assert len(names)==457
cases=set(names)
for n in names:
    cases.update(n[:i] for i in range(1,len(n)))
    for i in range(len(n)):
        cases.update(n[:i]+c+n[i+1:] for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ01_$")
    for suffix in "ABCDEFGHIJKLMNOPQRSTUVWXYZ01_$":
        cases.add(n+suffix)
cases.update(("A_B","ADD-","A.D.D","MOVE0","JCRY2","JCRY00","FOOBARX","WARNING","SECTION"))
(w/"membership.c").write_text("#include <stdint.h>\n#include <stdio.h>\ntypedef uint64_t das_word_t;\n#define DAS_W(x) ((das_word_t)(x))\n#define DAS_NATIVE_STAGE 1\n#define DAS_NATIVE_LAYOUT_TABLE 1\n"+code+"""
int main(void)
{
    char name[32],lower[32];
    int expect,i;
    unsigned long count=0;
    while(scanf("%31s %d",name,&expect)==2) {
        for(i=0;name[i];++i)
            lower[i]=(char)(name[i]>='A'&&name[i]<='Z'?name[i]+32:name[i]);
        lower[i]=0;
        if(opcode_name_known(name)!=expect ||
           opcode_name_known(lower)!=expect) {
            fprintf(stderr,"membership %s expected %d\\n",name,expect);
            return 1;
        }
        count+=2;
    }
    printf("%lu membership comparisons PASS\\n",count);
    return 0;
}
""")
(w/"names.tsv").write_text("".join("%s %d\n"%(n,n in names) for n in sorted(cases)))
subprocess.run([os.environ.get("HOST_CC","cc"),"-std=c99","-O2",
    "-Wall","-Wextra","-o",str(w/"membership"),str(w/"membership.c")],check=True)
with (w/"names.tsv").open() as f:
    subprocess.run([str(w/"membership")],stdin=f,check=True)
