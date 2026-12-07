"""Generate native decoder policy probes and independent positive images."""
from pathlib import Path
import struct
import sys
w=Path(sys.argv[1])
cases={
    "BASEOK":("MoVeI 1,7\nJrStF 0\nJeN 0\nJcRy0 0\nIbP 0\nXcT 0\nHaLt 0\n",
              [0o201040000007,0o254100000000,0o254500000000,
               0o255200000000,0o133000000000,0o256000000000,0o254200000000]),
    "KERNELOK":("CoNo 0,0\nDaTaI 0,0\n",[0o700200000000,0o700040000000]),
    "BADADJ":("AdJsP 0\n",None),
    "BADPORT":("PoRtAl 0\n",None),
    "BADXCT":("XcT 1,0\n",None),
    "BADIBP":("IbP 1,0\n",None),
    "BADIO":("BlKi 0,0\n",None),
}
for name,(body,image) in cases.items():
    text=".TEXT\n.ENTRY START\nSTART:\n"+body
    (w/(name+".s")).write_text(text,encoding="ascii")
    b=text.encode("ascii");b+=b"\0"*(-len(b)%5)
    (w/(name+".A")).write_bytes(b"".join(struct.pack("<Q",
        sum(c<<(29-7*j) for j,c in enumerate(b[i:i+5])))
        for i in range(0,len(b),5)))
    if image is not None:
        (w/(name+".image")).write_bytes(b"".join(struct.pack("<Q",x) for x in image))
