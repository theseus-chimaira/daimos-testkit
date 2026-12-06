#!/bin/sh
set -eu
: "${DAS_ROOT:?candidate DAS source required}"
: "${BASELINE_DAS_ROOT:?frozen native phase source required}"
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
W=$(mktemp -d "$TMPDIR/das-scratch-native-20261206-v1.XXXXXX")
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
old="$here/../das-single-reference-20261206-v1"
trap 'echo "Evidence: $W"' EXIT
build() {
    root=$1
    shift
    "${CC:-cc}" -std=c99 -O2 -fno-builtin -Werror=implicit-function-declaration \
        -ffunction-sections -fdata-sections -Wl,--gc-sections \
        -I"$root" -I"$DAIMOS_REPO/system/kernel/boot" \
        -I"$DAIMOS_REPO/system/kernel/core" -I"$DAIMOS_REPO/system/kernel/drivers" \
        -I"$DAIMOS_REPO/system/kernel/fs" -I"$DAIMOS_REPO/system/kernel/mm" \
        -I"$DAIMOS_REPO/system/kernel/modules" -I"$DAIMOS_REPO/system/kernel/proc" \
        -I"$DAIMOS_REPO/system/kernel/storage" -I"$DAIMOS_REPO/userland/libc" \
        -I"$PDP10_PREFIX/include" "$@"
}
for p in 1 2; do
    build "$BASELINE_DAS_ROOT" -DTEST_PHASE$p=1 "$old/driver-v1.c" \
        "$old/monitor-v1.c" -o "$W/phase$p"
done
build "$DAS_ROOT" "$old/driver-v1.c" "$old/monitor-v1.c" -o "$W/direct"
build "$DAS_ROOT" -DDAS_NATIVE_STAGE=0 -c "$here/driver-v1.c" -o "$W/resident.o"
for id in 1 2 3 4 5 6; do
    build "$DAS_ROOT" -DDAS_NATIVE=1 -DDAS_NATIVE_STAGE=$id -c "$DAS_ROOT/das.c" \
        -o "$W/stage$id.o"
done
build "$DAS_ROOT" "$W/resident.o" "$W/stage1.o" "$W/stage2.o" "$W/stage3.o" \
    "$W/stage4.o" "$W/stage5.o" "$W/stage6.o" "$here/monitor-v1.c" "$here/dispatch-mock-v1.c" -o "$W/staged"
python3 "$old/fixtures-v1.py" "$W"
python3 "$here/../das-overlay-physical-20261206-v1/set-fixtures-v1.py" "$W"
cd "$W"
mkdir SCRATCH WORK TEMP TAPE
unset DAS_SCRATCH
count=0
for source in SIMPLE MACROS FORWARD LITERALS SECTION LARGE WORD36 SETMIX SETTEXT; do
    for format in A S; do
        for output in DXR DOBJ; do
            if [ "$source" = WORD36 ] && [ "$output" = DXR ]; then continue; fi
            opt=
            if [ "$output" = DOBJ ]; then opt=-C; fi
            ./phase1 -"$format" $opt -O "BASE.$output" "$source.$format"
            ./phase2 -O "BASE.$output"
            ./direct -"$format" $opt -O "ONE.$output" "$source.$format"
            ./staged -"$format" $opt -O "STAGE.$output" "$source.$format"
            cmp "BASE.$output" "ONE.$output"
            cmp "BASE.$output" "STAGE.$output"
            echo "PASS: $source $format $output"
            count=$((count+1))
            rm -f "BASE.$output" "ONE.$output" "STAGE.$output"
        done
    done
done
if find . -maxdepth 1 -type f | grep -Eq '\.(D2R|O2R|DSY|OSY|DLT|OLT|DRP|ORP|D1R|O1R|DRM|ORM|DOR|OOR)$'; then
    echo 'scratch files survived' >&2
    exit 1
fi
echo "PASS: $count phase/direct/staged differential cells and scratch cleanup"

# Verify override and error policy using the actual staged source.
DAS_SCRATCH=/MISSING ./staged -T /TAPE -A -O TEST.DXR SIMPLE.A
DAS_SCRATCH=/WORK ./staged -A -O ENV.DXR SIMPLE.A
cmp TEST.DXR ENV.DXR
if DAS_SCRATCH=/MISSING ./staged -A -O BAD.DXR SIMPLE.A; then exit 1; fi
if DAS_SCRATCH= ./staged -A -O BAD.DXR SIMPLE.A; then exit 1; fi
printf 'stale sentinel' >SCRATCH/D000005Y
if ./staged -A -O BAD.DXR SIMPLE.A; then exit 1; fi
test "$(cat SCRATCH/D000005Y)" = 'stale sentinel'
rm SCRATCH/D000005Y
test ! -e BAD.DXR
for dir in SCRATCH WORK TEMP TAPE; do
    test -z "$(ls -A "$dir")"
done
echo 'PASS: native scratch precedence, refusal, stale-file preservation and cleanup'
