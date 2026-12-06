#!/bin/sh
# Use a frozen, matched host DAS/DAS2 pair, never an ambient PATH tool.
set -eu
: "${HOST_DAS:?absolute path to the freshly built host das}"
: "${FIXTURES:?existing fixture directory}"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
test -x "$HOST_DAS"
test -x "$(dirname "$HOST_DAS")/das2"
python3 "$here/packed-fixtures-v1.py" "$FIXTURES"
"$HOST_DAS" -A -O "$FIXTURES/PACKMIX.DXR" "$FIXTURES/PACKMIX.s"
"$HOST_DAS" -A -C -O "$FIXTURES/PACKMIX.DOBJ" "$FIXTURES/PACKMIX.s"
# Independent invariant: SIXBIT /DAS/ is zero-padded. The older DAS
# routine indexed beyond its NUL terminator and could emit garbage.
python3 - "$FIXTURES" <<'PY'
from pathlib import Path
import struct
import sys
root = Path(sys.argv[1])
for ext in ("DXR", "DOBJ"):
    words = [x for x, in struct.iter_unpack("<Q",
             (root / ("PACKMIX." + ext)).read_bytes())]
    assert words.count(0o444163000000) == 1, ext
    assert 0o444163000013 not in words, ext
PY
