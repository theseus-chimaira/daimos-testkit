"""Independent integer-expression oracle; no DAS evaluation of expected values."""
from pathlib import Path
import random
import struct
import sys
w=Path(sys.argv[1])
mask=(1<<36)-1
rng=random.Random(20261206)
def signed(n):
    n &= mask
    return n if n < (1<<35) else n-(1<<36)
def calc(a,b,op):
    if op=="+": return (a+b)&mask
    if op=="-": return (a-b)&mask
    if op=="*": return (a*b)&mask
    if op=="&": return a&b
    if op=="^": return a^b
    if op=="|": return a|b
    if op=="<<": return 0 if b>=36 else (a<<b)&mask
    if op==">>": return (signed(a)>>min(b,36))&mask
    a,b=signed(a),signed(b)
    if not b: raise ZeroDivisionError
    q=abs(a)//abs(b)
    if (a<0)!=(b<0):q=-q
    return (q if op=="/" else a-q*b)&mask
def gen(depth):
    if depth==0:
        n=rng.randrange(1<<36)
        return "0o%o"%n,n
    a,x=gen(depth-1);b,y=gen(depth-1)
    op=rng.choice(["+","-","*","/","%","&","|","^","<<",">>"])
    if op in ("/","%") and not y: b,y="1",1
    if op in ("<<",">>"):y=rng.randrange(45);b=str(y)
    e="("+a+op+b+")";v=calc(x,y,op)
    for prefix in rng.choice(["","-","~","-~","~-","~~-","-~~","+-"])[::-1]:
        e=prefix+e
        if prefix=="-": v=(-v)&mask
        if prefix=="~": v=(~v)&mask
    return e,v
rows=[
    ("1+2*3",7),("20/3/2",3),("20/(3/2)",20),
    ("1+2<<3",24),("1|2^3&4",3),("1-2-3",(-4)&mask),
    ("1-(2-3)",2),("~0",mask),("-~0",1),("~-0",mask),
    ("1+("*50+"1"+")"*50,51),
    ("("*124+"1"+")"*124,1),
    ("-"*248+"1",1),
    ("~"*247+"0",mask),
]
# The line limit is 255 chars including all syntax before NUL.
# Keep manual boundary cases within the existing 255-character input.
rows += [gen(rng.choice([1,2,3])) for _ in range(72)]
rows=[(e,v) for e,v in rows if len(".WORD "+e)<=255]
head=".TEXT\n.ENTRY START\nSTART: MOVEI 1,1\n";tail="JRST START\n"
def a7(name,text):
    b=text.encode("ascii");b+=b"\0"*(-len(b)%5)
    (w/name).write_bytes(b"".join(struct.pack("<Q",
        sum(c<<(29-7*j) for j,c in enumerate(b[i:i+5])))
        for i in range(0,len(b),5)))
a7("EXMIX.A",head+"".join(".WORD "+e+"\n" for e,_ in rows)+tail)
(w/"EXMIX.s").write_text(head+"".join(".WORD 0o%012o\n"%(v&mask) for _,v in rows)+tail,encoding="ascii")
(w/"expressions.tsv").write_text("".join("%s\t%012o\n"%(e,v&mask) for e,v in rows),encoding="ascii")
print(len(rows),"independent expression values")
