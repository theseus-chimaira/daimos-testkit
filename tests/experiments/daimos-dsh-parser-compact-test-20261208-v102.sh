#!/bin/sh
# Compact null-diagnostic parser matrix with actual V101b validator.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-parser-compact-test-v102.XXXXXX")
echo "V102 compact parser differential evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$base -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
parser=$1
lexer=$2
src="$base/daimos-dsh-parser-compact-test-20261208-v102.c"
wire="$w/actual-wire-v83.c"
python3 - "$base/daimos-dsh-executor-20261208-v101b.c" "$wire" <<'PYWIRE'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
a=s.index('static const unsigned int shape[]')
b=s.index('/* Source workers',a)
Path(sys.argv[2]).write_text('#include "daimos-dsh-postfix-20261207-v62.h"\n#include "dsh_lex.h"\n'+s[a:b])
PYWIRE
lower="$base/daimos-dsh-postfix-lower-20261207-v62.c"
# Keep old independent parser/lowerer as reference, not the new parser.
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$src" "$parser" "$lexer" "$lower" "$wire" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$DAIMOS_REPO/userland/dsh/dsh_parse.c" -o "$w/host"
"$w/host"
for s in dsh_s6 dsh_lex dsh_parse; do
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_S6 $incs -S "$DAIMOS_REPO/userland/dsh/$s.c" -o "$w/$s.s"
done
for s in "$src" "$parser" "$lexer" "$wire" "$lower"; do
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$s" -o "$w/$(basename "$s" .c).s"
done
for emu in simh aap; do
    mode=step; [ "$emu" != simh ] || mode=go
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 12000000 --timeout 120 --workdir "$w/$emu" --name dsh_parser_compact_v102 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/"*.s "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$emu.log" 2>&1 || { tail -35 "$w/$emu.log"; exit 1; }
    echo "V102 compact parser GCC $emu: PASS"
done
