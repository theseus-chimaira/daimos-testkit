#!/bin/sh
set -eu
: "${DAS_ROOT:?}"
: "${OLD_RESIDENT_IMAGE:?V2 placeholder DXR}"
: "${OLD_RESIDENT_MAP:?V2 placeholder map}"
: "${OLD_FINAL_IMAGE:?V2 final DXR}"
: "${OLD_FINAL_MAP:?V2 final map}"
: "${OLD_BUNDLE:?V2 DOVL01}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
log=$(mktemp "$TMPDIR/das-user-budget-v1.XXXXXX")
if "${PDP10_PREFIX:?}/bin/ovlpack" --manifest-symbol das_overlay_manifest --window-symbol das_overlay_window --max-user-words 15360 \
    --verify-bundle "$OLD_BUNDLE" --resident-image "$OLD_RESIDENT_IMAGE" \
    --resident-map "$OLD_RESIDENT_MAP" --final-image "$OLD_FINAL_IMAGE" \
    --final-map "$OLD_FINAL_MAP" >"$log" 2>&1; then
    echo "FAIL: V2 incorrectly accepted; evidence $log" >&2
    exit 1
fi
grep -F 'rounded resident extent 16384 exceeds user budget 15360' "$log"
echo "PASS: V2 correctly rejected; evidence $log"
