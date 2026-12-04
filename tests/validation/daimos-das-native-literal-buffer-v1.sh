#!/bin/sh
# Test actual DAS2 code, plus the old alias as a negative control.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
: "${DAS_ROOT:?}" "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/das-native-literal-buffer-test-v1.XXXXXX")
trap 'echo "Evidence: $work"' EXIT
mkdir "$work/mutant"
python3 - "$DAS_ROOT/das.c" "$work/mutant/das.c" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
a=s.index('static int lit_find_text(')
b=s.index('static void add_lit_text(',a)
t=s[a:b]
assert t.count('record = das_native_phase_line;') == 1
s=s[:a]+t.replace('record = das_native_phase_line;', 'record = das_native_output_buffer;')+s[b:]
Path(sys.argv[2]).write_text(s)
PY
for profile in production mutant; do
    src=$DAS_ROOT
    test "$profile" != mutant || src=$work/mutant
    "${CC:-cc}" -std=c99 -O2 -fno-builtin -ffunction-sections -fdata-sections -Wl,--gc-sections \
        -I"$src" -I"$DAS_ROOT" \
        -I"$DAIMOS_REPO/system/kernel/boot" -I"$DAIMOS_REPO/system/kernel/core" \
        -I"$DAIMOS_REPO/system/kernel/drivers" -I"$DAIMOS_REPO/system/kernel/fs" \
        -I"$DAIMOS_REPO/system/kernel/mm" -I"$DAIMOS_REPO/system/kernel/modules" \
        -I"$DAIMOS_REPO/system/kernel/proc" -I"$DAIMOS_REPO/system/kernel/storage" \
        -I"$DAIMOS_REPO/userland/libc" -I"$PDP10_PREFIX/include" \
        "$here/daimos-das-native-literal-buffer-v1.c" -o "$work/$profile.bin"
    rc=0
    "$work/$profile.bin" || rc=$?
    if test "$profile" = production; then test "$rc" -eq 0; else test "$rc" -eq 4; fi
done
echo 'PASS: original output-buffer alias rejected'
