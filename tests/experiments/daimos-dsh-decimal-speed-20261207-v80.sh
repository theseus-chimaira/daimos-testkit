#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-decimal-speed-v80.XXXXXX")
echo "Decimal speed evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
# Extract the actual original output routine, leaving its label and branches intact.
python3 - "$1" "$w/old-put.s" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text();a=s.index('\n\t.globl\tu_put_uint\n');b=s.index('\n\t.globl\tu_put_octal\n',a)
Path(sys.argv[2]).write_text('\t.abi native71\n\t.text\n'+s[a:b])
PY
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-decimal-speed-20261207-v80.c" -o "$w/caller.s"
for v in old new; do
    if [ "$v" = old ]; then env=$2; put="$w/old-put.s"; else env=$3; put="$base/daimos-dsh-put-uint-20261207-v80.s"; fi
    p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/$v" --name dsh_decimal_v80 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/caller.s" "$env" "$put" "$DAIMOS_REPO/userland/libc/uint-s6-v1.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$v.log" 2>&1 || { tail -30 "$w/$v.log"; exit 1; }
    printf '%s ' "$v"; awk '/^P10RUN_STOP_V1 HALT /{print $4}' "$w/$v/dsh_decimal_v80.report.txt"
done
