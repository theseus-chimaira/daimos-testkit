#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${1:?original init source}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-startup-test-v240.XXXXXX")
echo "V240 evidence: $w"
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")" && pwd)}
d=$DAIMOS_REPO/userland/dsh
lib=$DAIMOS_REPO/userland/libc
python3 - "$1" "$d" "$w" <<'PY'
from pathlib import Path
import sys
a,d,w=map(Path,sys.argv[1:])
s=a.read_text()
i=s.index('static int\ndsh_split_env(')
j=s.index('void\ndsh_state_init(',i)
old=s[i:j].replace('static int\ndsh_split_env(', 'int\nold_split_v232(',1)
s=(d/'dsh_init.c').read_text()
i=s.index('static int\ndsh_split_env(')
j=s.index('static int\ndsh_line_from_counted(',i)
new=s[i:j].replace('static int\ndsh_split_env(', 'int\nnew_split_v232(',1).replace('dsh_split_env(envp','new_split_v232(envp')
s=(d/'dsh_s6.c').read_text()
i=s.index('/* Both fixed strings and packed alias records')
j=s.index('/* One counted SIXBIT record of six-bit class values.',i)
(w/'split.s.c').write_text('#include "dsh_init.h"\n'+old+new+s[i:j])
PY
incs="-I$d -I$lib -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
for src in "$base/daimos-dsh-env-split-test-20261209-v232.c" "$w/split.s.c"; do
 "$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$src" -o "$w/$(basename "$src" .c).s"
done
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/simh" --name env_split_v232 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/daimos-dsh-env-split-test-20261209-v232.s" "$w/split.s.s" "$d/dsh_var_pdp6.s" "$d/dsh_s6_pdp6_v20.s" "$lib/s6_slice-v1.s" "$lib/s6_find-v1.s" > "$w/simh.log" 2>&1 || { tail -30 "$w/simh.log"; exit 1; }
echo "V232 SIMH: 4356 length pairs,104 missing separators, startup/ownership/refusal and original variable tests PASS"
