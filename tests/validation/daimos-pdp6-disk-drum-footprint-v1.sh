#!/bin/sh
# Reproducible PDP-6 GCC footprint probe for a disk+drum low-memory root.
# No optional GE/DCS/device MRES is selected in the strict variant.
set -eu

: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR
mkdir -p "$TMPDIR"

tag=daimos-pdp6-disk-drum-footprint-v1
build=${DAIMOS_FOOTPRINT_BUILD_V1:-$TMPDIR/$tag-build}
report=${DAIMOS_FOOTPRINT_REPORT_V1:-$TMPDIR/$tag-report.txt}
boot=$build/system/boot/pdp6
mkdir -p "$boot"

# The selected package names are checked against the exact linker inputs;
# they are not an estimate derived from the size of source files.
packages='cty clk pclk softclock monitorfs tty dsk drm swapv481 blockset d6fs'
objects=
for name in $packages; do
    objects="$objects $boot/$name-mres.dobj"
done

log=$TMPDIR/$tag-make.log
set +e
PATH="$PDP10_PREFIX/bin:$PATH" \
    make -C "$DAIMOS_REPO/system/boot/pdp6" permanent-size \
        BUILD_ROOT="$build" BOOT_PROFILE=lowmem \
        BOOT_CORE_WORDS=0200000 ROOT=disk BOOT=dsk \
        COMPILER=gcc KINIT_BADMAP=0 \
        MRES_PACKAGE_OBJS="$objects" >"$log" 2>&1
make_rc=$?
set -e

awk '/^KCORE[[:space:]]|^MRES[[:space:]]|^PKG[[:space:]]|^KCORE\+MRES[[:space:]]|^PERMANENT_LAST[[:space:]]|^SINGLE_ROOT[[:space:]]|^MULTI_ROOT[[:space:]]|^MULTI_LAST[[:space:]]/ { print }' \
    "$log" >"$report"

if ! grep -q '^KCORE+MRES ' "$report"; then
    cat "$log" >&2
    echo "$tag: link or footprint extraction failed" >&2
    exit 1
fi

resident=$(awk '$1 == "KCORE+MRES" { print $3 }' "$report")
last=$(awk '$1 == "PERMANENT_LAST" { print $3 }' "$report")
printf 'BUILD_RESULT %s\n' "$make_rc" >>"$report"
if [ "$last" -gt 16383 ]; then
    printf 'PERMANENT_LIMIT FAIL (last=%s, max=16383)\n' "$last" >>"$report"
else
    printf 'PERMANENT_LIMIT PASS\n' >>"$report"
fi
printf 'PROFILE root=disk drum=enabled compiler=gcc core=64K packages=%s\n' \
    "$packages" >>"$report"
printf 'KCORE+MRES=%s words; report=%s\n' "$resident" "$report"
cat "$report"

# A successful measurement need not meet the architectural resident limit.
# It is an experiment report, not a bypass of the production size gate.
