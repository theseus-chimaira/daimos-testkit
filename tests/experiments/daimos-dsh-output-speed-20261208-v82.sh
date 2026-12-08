#!/bin/sh
# Same curated validation caller, exact old shell output assembly.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-output-speed-v82.XXXXXX")
echo "Output speed evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/libc
incs="-I$lib -I$DAIMOS_REPO/userland/dsh -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
python3 - "$base" "$lib/u.c" "$w" <<'PY'
from pathlib import Path
import sys
base,src,w=map(Path,sys.argv[1:]);s=(base/'dsh-v81-replay-20261207/asm/libc/u.s').read_text();a=s.index('\n\t.globl\tu_puts\n');b=s.index('\n\t.globl\tu_crlf\n',a);c=s.index('; Preserve u_put_uint');d=s.index('\n\t.bss',c);(w/'old-u.s').write_text('\t.abi native71\n\t.text\n'+s[a:b]+s[c:d])
s=(base/'dsh-v79-replay-20261207/asm/dsh/dsh_s6.s').read_text();a=s.index('\n\t.globl\tdsh_s6_put\n');(w/'old-dsh.s').write_text('\t.abi native71\n\t.text\n'+s[a:]);s=src.read_text();a=s.index('int\nu_put_s6(');b=s.index('\n}',a)+2;(w/'old-counted.c').write_text('#include "u.h"\n'+s[a:b]+'\n')
PY
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -DOUTPUT_CURATED -S "$base/../validation/daimos-libc-native-output-20261207-v82.c" -o "$w/caller.s"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$w/old-counted.c" -o "$w/old-counted.s"
for v in old new; do
    if [ "$v" = old ]; then set -- "$w/old-u.s" "$w/old-dsh.s" "$w/old-counted.s"; else set -- "$lib/puts-v1.s" "$lib/put-s6-v1.s" "$lib/put-uint-v1.s" "$lib/put-octal-v1.s" "$base/daimos-dsh-s6-put-20261207-v82.s"; fi
    p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 30000000 --timeout 120 --workdir "$w/$v" --name output_speed_v82 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/caller.s" "$@" "$lib/uint-s6-v1.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$v.log" 2>&1 || { tail -30 "$w/$v.log"; exit 1; }
    printf '%s ' "$v"; awk '/^P10RUN_STOP_V1 HALT /{print $4}' "$w/$v/output_speed_v82.report.txt"
done
