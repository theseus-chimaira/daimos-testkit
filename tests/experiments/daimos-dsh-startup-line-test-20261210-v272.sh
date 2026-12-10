#!/bin/sh
# Extend the existing V71 native range fixture to the DSH line bound.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")/../validation" && pwd)}
w=$(mktemp -d "$TMPDIR/dsh-startup-line-test-v272.XXXXXX")
echo "V272 native range evidence: $w"
sed -e 's/src\[25\],dst\[26\]/src[31],dst[32]/' -e 's/i<25U/i<31U/g' -e 's/i<26U/i<32U/g' -e 's/fill(144U)/fill(180U)/' -e 's/count=130U;count<=144U-first/count=166U;count<=180U-first/' -e 's/u_s6_find(src,144U/u_s6_find(src,180U/' "$base/daimos-libc-s6-range-20261207-v71.c" > "$w/test.c"
lib=$DAIMOS_REPO/userland/libc
incs="-I$lib -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$w/test.c" -o "$w/test.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/simh" --name dsh_startup_line_v272 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/test.s" "$lib/s6_slice-v1.s" "$lib/s6_find-v1.s" > "$w/simh.log" 2>&1 || { tail -30 "$w/simh.log"; exit 1; }
echo 'V272 SIXBIT range: 180-character bound, dirty padding and guard words PASS'
