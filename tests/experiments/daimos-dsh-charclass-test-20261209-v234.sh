#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${1:?packed or bits}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-charclass-native-v234.XXXXXX")
echo "V234 native class evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
d=$DAIMOS_REPO/userland/dsh
lib=$DAIMOS_REPO/userland/libc
python3 - "$d" "$w" <<'PY'
from pathlib import Path
import sys
d,w=map(Path,sys.argv[1:])
s=(d/'dsh_s6.c').read_text()
i=s.index('int\ndsh_charclass_v234(')
(w/'class.c').write_text('#include "dsh.h"\n'+s[i:])
PY
incs="-I$d -I$lib -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
extra=
[ "$1" != packed ] || extra=-DDSH_CLASS_OPERATORS_V234
for src in "$base/daimos-dsh-charclass-test-20261209-v234.c" "$w/class.c"; do
 "$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $extra $incs -S "$src" -o "$w/$(basename "$src" .c).s"
done
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/simh" --name class_v234 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/daimos-dsh-charclass-test-20261209-v234.s" "$w/class.s" "$d/dsh_s6_pdp6_v20.s" > "$w/simh.log" 2>&1 || { tail -30 "$w/simh.log"; exit 1; }
echo "V234 SIMH: 129 character classifications PASS"
