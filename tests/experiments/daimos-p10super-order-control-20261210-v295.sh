#!/bin/sh
# Positive fold-plan control for independent register order. No code installed.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/p10super-order-control-v295.XXXXXX")
echo "V295 control evidence: $w"
cat > "$w/a.s" <<'ASM'
.text
.globl order_a_v295
order_a_v295:
        CAIE 1,0
        JRST tail_a_v295
        MOVEI 1,7
        POPJ 17,
tail_a_v295:
        MOVE 2,4
        MOVE 3,5
        POPJ 17,
ASM
cat > "$w/b.s" <<'ASM'
.text
.globl order_b_v295
order_b_v295:
        CAIE 1,0
        JRST tail_b_v295
        MOVEI 1,6
        POPJ 17,
tail_b_v295:
        MOVE 3,5
        MOVE 2,4
        POPJ 17,
ASM
python3 - "$w" <<'PY'
import sys
from pathlib import Path
w=Path(sys.argv[1]);s=(w/'b.s').read_text();old='        MOVE 3,5\n        MOVE 2,4\n';assert s.count(old)==1;(w/'b-canonical.s').write_text(s.replace(old,'        MOVE 2,4\n        MOVE 3,5\n'))
PY
for n in a b b-canonical; do das -F -C -O "$w/$n.dobj" "$w/$n.s"; done
for n in b b-canonical; do p10fold -m 2 -P "$w/$n.fold" "$w/a.dobj" "$w/$n.dobj" > "$w/$n.log"; done
printf 'P10FOLD1\n' > "$w/empty.fold"
cmp "$w/empty.fold" "$w/b.fold"
printf 'P10FOLD1\nFOLD\t%s\t4\t%s\t4\t3\n' "$w/b-canonical.dobj" "$w/a.dobj" > "$w/expected.fold"
cmp "$w/expected.fold" "$w/b-canonical.fold"
echo 'V295 fold-order positive control PASS: 0 -> 3 planned words'
