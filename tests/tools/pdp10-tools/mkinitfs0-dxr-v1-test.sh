#!/bin/sh
# Test mkinitfs0 canonical DXR encoding support.
set -eu

: "${TMPDIR:?TMPDIR must be set}"

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
work="$TMPDIR/pdp10-tools-mkinitfs0-dxr-v1-test.$$"
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work"

# Canonical DXR: three header words, one TEXT word, one relocation word.
# The third header word declares one TEXT word and one stack word.
# Each 36-bit word occupies the low bits of a little-endian 64-bit container.
printf '\000\020\311\070\011\000\000\000\000\000\004\000\000\000\000\000\001\000\004\000\000\000\000\000\123\160\227\123\000\000\000\000\000\000\000\000\010\000\000\000' \
    > "$work/init.dxr"

"$root/mkinitfs0" --format words -o "$work/initfs.words" \
    "/SYSTEM/INIT:$work/init.dxr:555:dxr"

# The data section must contain all five DXR words verbatim.
tail -n 5 "$work/initfs.words" > "$work/data.words"

cat > "$work/expected.words" <<'EOF_WORDS'
447062210000
000001000000
000001000001
012345670123
400000000000
EOF_WORDS

cmp "$work/expected.words" "$work/data.words"
echo "mkinitfs0 DXR v1 test: PASS"
