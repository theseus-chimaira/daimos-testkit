#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
src=$1
w=$(mktemp -d "$TMPDIR/dsh-builtin-lookup-v64.XXXXXX")
echo "Builtin lookup evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$src" "$w" <<'PY'
from pathlib import Path
import sys
src,w=map(Path,sys.argv[1:])
s=src.read_text()
a=s.index('enum dsh_builtin_id {')
b=s.index('static int\ndsh_builtin_counted(',a)
(w/'lookup-v64.inc').write_text(s[a:b])
PY
incs="-I$w -I$base -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-builtin-lookup-test-20261207-v64.c" "$s6_test_source" -o "$w/host"
"$w/host"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-builtin-lookup-test-20261207-v64.c" -o "$w/test.s"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_S6 $incs -S "$s6_test_source" -o "$w/s6.s"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_BUILTIN_CURATED $incs -S "$base/daimos-dsh-builtin-lookup-test-20261207-v64.c" -o "$w/test-curated.s"
for emu in simh aap; do
    mode=step
    fixture="$w/test-curated.s"
    if [ "$emu" = simh ]; then mode=go; fixture="$w/test.s"; fi
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 150000000 --timeout 120 --workdir "$w/$emu" --name dsh_builtin_lookup_v64 --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$fixture" "$w/s6.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" > "$w/$emu.log" 2>&1 || { tail -35 "$w/$emu.log"; exit 1; }
    echo "Builtin lookup GCC $emu ($fixture): PASS"
done
