#!/bin/sh
# Validate a KCC-overlay prerequisite, not a working overlay loader.
set -eu
: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR
mkdir -p "$TMPDIR"
work="$TMPDIR/daimos-pdp6-gcc-overlay-sections-v1-$$"
mkdir -p "$work"
trap 'rm -rf "$work"' EXIT HUP INT TERM
src=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
gcc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
das="$PDP10_PREFIX/bin/das"
objdump="$PDP10_PREFIX/bin/pdp10-dec-none-objdump"

"$gcc" -std=c99 -Os -march=pdp6 -mcpu=pdp6 \
    -ffunction-sections -fdata-sections -fno-inline \
    -S "$src/daimos-pdp6-gcc-overlay-sections-v1.c" -o "$work/probe.s"

grep -q '\.PSECT[[:space:]]*\.text\.overlay_probe_helper_v1/ronly' "$work/probe.s"
grep -q '\.PSECT[[:space:]]*\.text\.overlay_probe_caller_v1/ronly' "$work/probe.s"
"$das" -C -F -O "$work/probe.dobj" "$work/probe.s"
"$objdump" -h "$work/probe.dobj" >"$work/objdump.txt"
grep -Eq 'relocs=[1-9][0-9]*' "$work/objdump.txt"
printf '%s\n' 'daimos-pdp6-gcc-overlay-sections-v1: PASS (sections and relocation, not runtime overlay)'
