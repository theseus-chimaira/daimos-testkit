#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-run-native-v202.XXXXXX")
echo "V202 RUN differential evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src=$DAIMOS_REPO/userland/dsh
python3 - "$base/daimos-dsh-run-reference-20261209-v201.h" "$src/dsh_exec.c" "$w" <<'PY'
from pathlib import Path
import sys
a,b,w=map(Path,sys.argv[1:])
old=a.read_text()
new=b.read_text()
new=new[new.index('#ifdef DSH_NATIVE_RUN_V202'):new.index('/* Namespace presence')]
(w/'run-builders-v202.inc').write_text(old+'\n'+new)
PY
incs="-I$w -I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-run-native-20261209-v202.c" -o "$w/test.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/simh" --name dsh_run_v202 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/test.s" "$src/dsh_env_encode_pdp6_v65.s" "$src/dsh_run_append_pdp6_v65.s" "$src/dsh_s6_pdp6_v20.s" > "$w/simh.log" 2>&1 || { tail -35 "$w/simh.log"; exit 1; }
echo "V202 RUN/EXEC native differential SIMH PASS"
