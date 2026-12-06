#!/bin/sh
# Compare native single-image replay with the historical native phase pair.
set -eu
: "${DAS_ROOT:?candidate DAS source required}"
: "${BASELINE_DAS_ROOT:?baseline DAS source required}"
: "${DAIMOS_REPO:?DAIMOS source required}"
: "${PDP10_PREFIX:?tool prefix required}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
W=$(mktemp -d "$TMPDIR/das-single-reference-test-20261206-v1.XXXXXX")
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
trap 'echo "Evidence: $W"' EXIT
build() {
    root=$1
    name=$2
    shift 2
    "${CC:-cc}" -std=c99 -O2 -fno-builtin -ffunction-sections -fdata-sections -Wl,--gc-sections \
        -I"$root" -I"$DAIMOS_REPO/system/kernel/boot" \
        -I"$DAIMOS_REPO/system/kernel/core" -I"$DAIMOS_REPO/system/kernel/drivers" \
        -I"$DAIMOS_REPO/system/kernel/fs" -I"$DAIMOS_REPO/system/kernel/mm" \
        -I"$DAIMOS_REPO/system/kernel/modules" -I"$DAIMOS_REPO/system/kernel/proc" \
        -I"$DAIMOS_REPO/system/kernel/storage" -I"$DAIMOS_REPO/userland/libc" \
        -I"$PDP10_PREFIX/include" "$@" "$here/driver-v1.c" "$here/monitor-v1.c" \
        -o "$W/$name"
}
build "$BASELINE_DAS_ROOT" phase1 -DTEST_PHASE1=1
build "$BASELINE_DAS_ROOT" phase2 -DTEST_PHASE2=1
build "$DAS_ROOT" single
python3 "$here/fixtures-v1.py" "$W"
cd "$W"
for source in SIMPLE MACROS FORWARD LITERALS SECTION LARGE; do
    for format in A S; do
        for output in DXR DOBJ; do
            opt=
            if [ "$output" = DOBJ ]; then opt=-C; fi
            ./phase1 -"$format" $opt -O "BASE.$output" "$source.$format"
            ./phase2 -O "BASE.$output"
            ./single -"$format" $opt -O "ONE.$output" "$source.$format"
            cmp "BASE.$output" "ONE.$output"
            echo "PASS: $source $format $output"
            rm -f "BASE.$output" "ONE.$output"
        done
    done
done
for format in A S; do
    ./phase1 -"$format" -C -O BASE.DOBJ "WORD36.$format"
    ./phase2 -O BASE.DOBJ
    ./single -"$format" -C -O ONE.DOBJ "WORD36.$format"
    cmp BASE.DOBJ ONE.DOBJ
    echo "PASS: WORD36 $format DOBJ"
    rm -f BASE.DOBJ ONE.DOBJ
done
# No private phase/scratch files should survive successful assembly.
if find . -maxdepth 1 -type f | grep -Eq '\.(D2R|O2R|DSY|OSY|DLT|OLT|DRP|ORP|D1R|O1R|DRM|ORM|DOR|OOR)$'; then
    echo 'scratch files survived' >&2
    exit 1
fi
echo 'PASS: 26 native-source differential cells and scratch cleanup'
