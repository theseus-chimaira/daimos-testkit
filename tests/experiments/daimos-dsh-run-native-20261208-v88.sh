#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
w=$(mktemp -d "$TMPDIR/dsh-run-native-v88.XXXXXX")
echo "RUN native evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$1" "$2" "$w" <<'PY'
from pathlib import Path
import sys
a,b,w=map(Path,sys.argv[1:])
def extract(p):
    s=p.read_text()
    return s[s.index('/* Append a plain counted record.'):s.index('static int\ndsh_launch_path(')]
old=extract(a)
for name in ('append_record','append_path','append_env_record','build_run'):
    old=old.replace('dsh_'+name,'ref_'+name)
(w/'run-builders-v65.inc').write_text(old+'\n'+extract(b))
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-run-native-20261207-v65.c" -o "$w/test.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/simh" --name dsh_run_v88 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/test.s" "$base/daimos-dsh-run-env-20261208-v88.s" "$DAIMOS_REPO/userland/libc/s6_join-v1.s" "$base/daimos-dsh-run-append-pdp6-20261207-v65.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/simh.log" 2>&1 || { tail -35 "$w/simh.log"; exit 1; }
echo "RUN native differential SIMH PASS"

p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 30000000 --timeout 120 --workdir "$w/aap" --name dsh_run_v88 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/test.s" "$base/daimos-dsh-run-env-20261208-v88.s" "$DAIMOS_REPO/userland/libc/s6_join-v1.s" "$base/daimos-dsh-run-append-pdp6-20261207-v65.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/aap.log" 2>&1 || { tail -30 "$w/aap.log"; exit 1; }
echo 'RUN native differential AAP PASS'
