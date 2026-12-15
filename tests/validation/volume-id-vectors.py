"""Independent integer/calendar reference vectors for the native codec."""
from datetime import datetime, timedelta
from pathlib import Path
import sys

MASK = (1 << 36) - 1
MAX_SLOT = (1 << 30) - 1
ALPHABET = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ'
EPOCH = datetime(2000, 1, 1)


def crc(value):
    # Polynomial long division over GF(2), independent of the C feedback loop.
    work = value << 4
    for bit in range(39, 3, -1):
        if work & (1 << bit):
            work ^= 0b10011 << (bit - 4)
    return work


def encode(value):
    word = (value << 4) | crc(value)
    s = ''.join(ALPHABET[(word >> shift) & 31] for shift in range(35, -1, -5))
    return s[:4] + '-' + s[4:]


def scramble(raw):
    x = raw ^ (raw >> 17)
    x = x * 0o325471563215 % (1 << 36)
    x ^= x >> 13
    return ((x << 11) | (x >> 25)) & MASK


def bcd_clock(y, m, d, h, n, sec):
    bcd = (y % 100 // 10) * 16 + y % 10
    return ((y >= 2100) << 34) | (bcd << 26) | (m << 22) | (d << 17) | (h << 12) | (n << 6) | sec


def fields(dt):
    return dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second


date_cases = [(2000, 1, 1, 0, 0, sec) for sec in (0, 1, 3, 4, 7, 8, 59)]
date_cases += [(2000, 1, 1, 0, 1, 0), (2000, 2, 29, 0, 0, 0),
               (2000, 3, 1, 0, 0, 0), (2026, 12, 13, 12, 0, 37),
               (2099, 12, 31, 23, 59, 59), (2100, 1, 1, 0, 0, 0),
               (2100, 2, 28, 23, 59, 59), (2100, 3, 1, 0, 0, 0),
               (2104, 2, 29, 12, 0, 0), (2125, 12, 31, 23, 59, 59),
               fields(EPOCH + timedelta(seconds=MAX_SLOT * 4)),
               fields(EPOCH + timedelta(seconds=MAX_SLOT * 4 + 3)),
               fields(EPOCH + timedelta(seconds=(MAX_SLOT + 1) * 4)),
               (1999, 12, 31, 23, 59, 59), (2100, 2, 29, 0, 0, 0),
               (2026, 0, 1, 0, 0, 0), (2026, 1, 0, 0, 0, 0),
               (2026, 1, 1, 24, 0, 0), (2026, 1, 1, 0, 60, 0),
               (2026, 1, 1, 0, 0, 60)]
lines = ['struct date_vector { unsigned int year,month,day,hour,minute,second; int status; unsigned long value,clock; };',
         'static const struct date_vector dates[] = {']
for f in date_cases:
    try:
        val = int((datetime(*f) - EPOCH).total_seconds() // 4)
        assert 0 <= val <= MAX_SLOT
        status, clock = 0, bcd_clock(*f)
    except (ValueError, AssertionError):
        status, val, clock = -1, 123, 0
    lines.append('    { %s, %d, %dUL, 0%oUL },' % (', '.join(map(str, f)), status, val, clock))
lines.extend(['};', 'struct id_vector { unsigned long slot; unsigned int site; unsigned long id; char text[10]; };',
              'static const struct id_vector vectors[] = {'])
seen = set()
for slot in (0, 1, 12345, MAX_SLOT):
    for site in (range(1, 64) if slot == 0 else range(64)):
        raw = (slot << 6) | site
        ident = scramble(raw)
        assert ident != 0 and ident not in seen
        seen.add(ident)
        lines.append('    { %dUL, %dU, 0%oUL, "%s" },' % (slot, site, ident, encode(ident)))
lines.append('};')
Path(sys.argv[1]).write_text('\n'.join(lines) + '\n')
