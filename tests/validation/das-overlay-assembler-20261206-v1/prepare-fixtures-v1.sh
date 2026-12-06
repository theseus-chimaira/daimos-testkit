#!/bin/sh
# Generate independent word-file oracles using the frozen native phase pair.
set -eu
: "${BASELINE_DAS_ROOT:?frozen native phase source required}"
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${FIXTURES:?new fixture directory}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
mkdir "$FIXTURES"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
old="$here/../das-single-reference-20261206-v1"
for p in 1 2; do
    "${CC:-cc}" -std=c99 -O2 -fno-builtin \
        -ffunction-sections -fdata-sections -Wl,--gc-sections \
        -I"$BASELINE_DAS_ROOT" -I"$DAIMOS_REPO/system/kernel/boot" \
        -I"$DAIMOS_REPO/system/kernel/core" -I"$DAIMOS_REPO/system/kernel/drivers" \
        -I"$DAIMOS_REPO/system/kernel/fs" -I"$DAIMOS_REPO/system/kernel/mm" \
        -I"$DAIMOS_REPO/system/kernel/modules" -I"$DAIMOS_REPO/system/kernel/proc" \
        -I"$DAIMOS_REPO/system/kernel/storage" -I"$DAIMOS_REPO/userland/libc" \
        -I"$PDP10_PREFIX/include" -DTEST_PHASE$p=1 "$old/driver-v1.c" \
        "$old/monitor-v1.c" -o "$FIXTURES/phase$p"
done
python3 "$old/fixtures-v1.py" "$FIXTURES"
set -- 'SIMPLE A DXR' 'MACROS S DXR' 'LITERALS A DOBJ' 'FORWARD S DOBJ' 'WORD36 S DOBJ'
if [ "${EXTRA_SET_CASES:-0}" = 1 ]; then
    python3 "$here/../das-overlay-physical-20261206-v1/set-fixtures-v1.py" "$FIXTURES"
    set -- "$@" 'SETMIX S DXR' 'SETTEXT S DXR'
fi
cd "$FIXTURES"
for spec do
    set -- $spec
    opt=
    if [ "$3" = DOBJ ]; then opt=-C; fi
    ./phase1 -"$2" $opt -O "$1.$3" "$1.$2"
    ./phase2 -O "$1.$3"
done
