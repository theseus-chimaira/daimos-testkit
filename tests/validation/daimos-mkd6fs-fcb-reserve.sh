#!/bin/sh
# Validate source-built formatter's configurable reserve and default layout.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
w=$(mktemp -d "$TMPDIR/daimos-mkd6fs-fcb-reserve.XXXXXX")
trap 'echo "Evidence: $w"' EXIT
make -C "$DAIMOS_REPO/tools/host" BUILD_ROOT="$w" "$w/tools/host/mkdsk" "$w/tools/host/mkd6fs" "$w/tools/host/d6fsck" >/dev/null
cc -std=c99 -O2 -Wall -Wextra -Werror -I"$DAIMOS_REPO/tools/host" "$repo/tools/d6fs-capacity.c" -o "$w/capacity"
: > "$w/boot.words"
for mode in default 64 2048; do
    disk=$w/disk-$mode
    mkdir "$disk"
    "$w/tools/host/mkdsk" -n 1 -m clean -p "$w/boot.words" -o "$disk" --d6fs-layout --logstore-blocks 0 --swap-tail-blocks 0 --spare-blocks 0 --member-sectors 020000 > "$w/mkdsk-$mode.log" 2>&1
    set -- -n 1 -d "$disk"
    reserve=512
    if [ "$mode" != default ]; then reserve=$mode; set -- "$@" --free-fcbs "$reserve"; fi
    "$w/tools/host/mkd6fs" "$@" > "$w/format-$mode.log" 2>&1
    "$w/tools/host/d6fsck" -n 1 -d "$disk" > "$w/check-$mode.log" 2>&1
    report=$("$w/capacity" "$disk" 1)
    printf '%s: %s\n' "$mode" "$report"
    free=$(printf '%s\n' "$report" | sed -n 's/^FCBs total=[0-9]* free=\([0-9]*\) used=.*/\1/p')
    test "$free" -ge "$reserve" && test "$free" -lt "$((reserve+8))"
done
for value in -1 262144 999999999999999999999 X 12X ''; do
    if "$w/tools/host/mkd6fs" --free-fcbs "$value" > "$w/invalid.log" 2>&1; then exit 1; fi
    grep -q 'invalid free FCB count' "$w/invalid.log"
done
echo 'PASS: default/64/2048 FCB reserves, rounding, fsck and malformed count rejection'
