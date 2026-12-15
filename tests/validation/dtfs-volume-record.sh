#!/bin/sh
# Current one-word DTVOL format; actual native assembler code.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dtfs-volume-record.XXXXXXXX")
echo "DTFS record evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
fs="$DAIMOS_REPO/system/kernel/fs"
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=c89 -Os -fno-builtin -fno-common -march=pdp6 -S "$base/dtfs-volume-record.c" -o "$w/test.s"
for emu in simh aap; do
    mode=go; [ "$emu" != aap ] || mode=step
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --timeout 120 --workdir "$w/$emu" --name dtfs_volume_record --expect __test_exit=0 \
        "$base/daimos-test-crt0.s" "$w/test.s" "$fs/dtfs_intent_validate.s" "$fs/dtfs_intent_arm.s" "$fs/dtfs_intent_verify.s" "$fs/dtfs_intent_clean.s" > "$w/$emu.log" 2>&1 || { tail -35 "$w/$emu.log"; exit 1; }
    echo "$emu PASS: validator, 128 single-word corruptions, retired formats, raw arm/verify/clean and I/O faults"
done
