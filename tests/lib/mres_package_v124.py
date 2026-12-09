"""Read an actual host-DLINK MRES1 package (DOBJ1 DATA-only wrapper).

Expose its unrelocated image, BSS and complete two-bit relocation map.
This is not a DXR decoder and never manufactures a DXR companion.
"""
from pathlib import Path
import struct

HALF = (1 << 18) - 1


def sixbit(s):
    n = 0
    for ch in s:
        n = (n << 6) | (ord(ch) - 32)
    return n


def read_mres(path):
    raw = Path(path).read_bytes()
    if len(raw) % 8 or len(raw) < 8 * 8:
        raise ValueError('truncated MRES object')
    w = struct.unpack('<' + 'Q' * (len(raw) // 8), raw)
    if any(v >> 36 for v in w):
        raise ValueError('non-36-bit MRES object word')
    if (w[0], w[3]) not in ((sixbit('DOBJ1 '), 0),
                            (sixbit('DOBJ1A'), 71),
                            (sixbit('DOBJ1A'), 72)):
        raise ValueError('invalid MRES DOBJ1 header/ABI')
    if w[1] >> 18 or w[2] != 1 or w[4] or w[5] != sixbit('MRES1 '):
        raise ValueError('invalid MRES package header')
    end = 5 + w[1]
    if end + 2 >= len(w):
        raise ValueError('missing package symbol')
    symbol = w[end] >> 18
    n = symbol & 63
    # One defined DATA symbol at offset zero, no relocations on wrapper.
    if (w[end] & HALF or symbol != ((1 << 15) | (2 << 12) | n)
            or not n or w[end+1] or end+2+(n+3)//4 != len(w)):
        raise ValueError('invalid MRES package symbol')
    iw, bw = w[6] >> 18, w[6] & HALF
    rw, ne = w[7] >> 18, w[7] & HALF
    ew = (ne + 1) // 2
    if (not iw or iw+bw > HALF or ne > 32 or rw != (iw+17)//18
            or end != 8+ew+iw+rw):
        raise ValueError('invalid MRES image or map extent')
    exports = tuple((w[8+i//2] >> (18 if i%2 == 0 else 0)) & HALF
                    for i in range(ne))
    if any(e >= iw+bw for e in exports) or (ne%2 and w[8+ew-1]&HALF):
        raise ValueError('invalid MRES exports')
    image = w[8+ew:8+ew+iw]
    bitmap = w[8+ew+iw:end]
    if iw%18 and bitmap[-1] & ((1 << (2*(18-iw%18))) - 1):
        raise ValueError('invalid MRES relocation padding')
    return image, bw, bitmap, exports
