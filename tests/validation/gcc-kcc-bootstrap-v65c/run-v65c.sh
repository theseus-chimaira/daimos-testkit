#!/bin/sh
# Regression oracle: currently fails on the installed GCC 3.2.
set -eu
: "${TMPDIR:=$HOME/tmp}" "${PDP10_PREFIX:?}" "${PDP10_TESTKIT:=$HOME/git/pdp10-testkit}"
export TMPDIR
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
w=$(mktemp -d "$TMPDIR/gcc-kcc-bootstrap-test-v65c.XXXXXX")
echo "Evidence: $w"
"${PDP10_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}" \
    -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -ffreestanding \
    -S "$here/record-padding-v65c.c" -o "$w/record.s"
s="$PDP10_TESTKIT/support"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
    --exec-mode step --step-limit 300000 --timeout 20 \
    --workdir "$w/guest" --name gcc-record-padding-v65c \
    --expect __test_exit=0 "$s/crt0-upstream-v1.s" "$w/record.s" \
    "$s/exit-v1.s" "$s/abort-v1.s"
