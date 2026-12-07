"""Compare the actual V18/V19 staged C classifiers on the host.

Extract the original and candidate functions with their preprocessor
guards. This is a frozen behavior test, not a PDP-6 ISA oracle.
"""
import os
from pathlib import Path
import re
import subprocess
import sys

w=Path(sys.argv[3])
w.mkdir()
for name,source in zip(("old","new"),sys.argv[1:3]):
    s=Path(source).read_text()
    def between(a,b):
        x=s.index(a)
        return s[x:s.index(b,x)]
    enum=between("enum das_token {","struct das_parsed_line")
    helpers=between("static int das_ascii_upper(int c)","\n#else\nstatic int streqi")
    # Keep the native inner guard balanced.
    helpers+="\n#endif\n"
    keys=between("#define DAS_TCH(c)","#if !defined(DAS_NATIVE_PHASE1_ONLY)")
    # This includes the stage guard and stops after isname0/isname.
    # The helper functions themselves are native only here.
    start=s.index("/* Exact case-insensitive keys, never silently delete characters.")
    end=s.index("#if !defined(DAS_NATIVE_PHASE1_ONLY)",start)
    mnemonic=s[start:end]
    decoder=between("static const das_word_t das_op_family_v18[]","\n#endif")
    start=s.index("/* One 36-bit word per fixed-AC alias:")
    end=s.index("#if !defined(DAS_NATIVE_PHASE1_ONLY)",start)
    aliases=s[start:end]
    (w/(name+".c")).write_text(
        "#include <stdint.h>\n#include <stddef.h>\n#include <ctype.h>\n"
        "typedef uint64_t das_word_t;\n#define DAS_W(x) ((das_word_t)(x))\n"
        "#define DAS_NATIVE 1\n#define DAS_NATIVE_STAGE 1\n"
        "#define DAS_NATIVE_LAYOUT_TABLE 1\n"
        "struct asmctx { int unused; };\n"+enum+helpers+mnemonic+
        keys+decoder+"\n"+aliases+
        "\nint "+name+"_token(const char *s){return classify_token(0,s);}\n"
        "int "+name+"_known(const char *s){return opcode_name_known(s);}\n"
        "unsigned long "+name+"_key(const char *s){return mnemonic_key5(s);}\n")
old=Path(sys.argv[1]).read_text()
names=set()
for line in old.splitlines():
    if "DAS_TOKEN_ENTRY(DAS_KEY" in line:
        names.add("".join(re.findall(r"'([A-Z])'",line)))
names.update(("SECTION","WARNING","P2ALIGN","SECTIO","WARNIN"))
# Include all recognized mnemonic and I/O/alias names.
oracle=Path(__file__).parent.parent/"das-op-family-20261206-v1/oracle-v17.tsv"
names.update(l.split()[0] for l in oracle.read_text().splitlines())
names.update("""PORTAL JRSTF XJRSTF XJEN XPCW JEN SFM XJRST JFOV JOV
CLRSCH RDUBR CLRPT WRUBR WREBR RDEBR RDSPB RDCSB RDPUR RDCSTM
RDTIME RDINT RDHSB SPM WRSPB WRCSB WRPUR WRCSTM WRTIME WRINT
WRHSB LPMR JCRY JCRY0 JCRY1 BLKI DATAI BLKO DATAO CONO CONI
CONSZ CONSO""".split())
cases=set(names)
for n in names:
    cases.update(n[:i] for i in range(1,len(n)))
    for i in range(len(n)):
        cases.update(n[:i]+c+n[i+1:] for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_.$%")
    for c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_.$%":
        cases.add(n+c)
cases.update(("A.B","ADDQ","SECTIONX","P2ALIG","P2ALIGNX","WARNINGX"))
(w/"names.txt").write_text("".join(n+"\n" for n in sorted(cases)))
(w/"check.c").write_text("""
#include <stdio.h>
int old_token(const char *),new_token(const char *);
int old_known(const char *),new_known(const char *);
unsigned long old_key(const char *),new_key(const char *);
int main(void)
{
    char s[80];
    unsigned long count=0;
    int i, pass;
    while(scanf("%79s",s)==1) {
        for(pass=0;pass<2;++pass) {
            if(old_token(s)!=new_token(s) ||
               old_known(s)!=new_known(s) ||
               old_key(s)!=new_key(s)) {
                fprintf(stderr,"mismatch %s token %d/%d known %d/%d key %lo/%lo\\n",
                  s,old_token(s),new_token(s),old_known(s),new_known(s),
                  old_key(s),new_key(s));
                return 1;
            }
            ++count;
            for(i=0;s[i];++i)
                if(s[i]>='A'&&s[i]<='Z') s[i]+='a'-'A';
        }
    }
    printf("%lu classifier/key comparisons PASS\\n",count);
    return 0;
}
""")
# Use the actual code, not a separately implemented classifier.
subprocess.run([os.environ.get("HOST_CC","cc"),"-std=c99","-O2",
    "-o",str(w/"check"),str(w/"old.c"),str(w/"new.c"),str(w/"check.c")],check=True)
with (w/"names.txt").open() as f:
    subprocess.run([str(w/"check")],stdin=f,check=True)
