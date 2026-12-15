#!/bin/sh
# Link the production DSH line loop and SIXBIT specialization on the host.
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/edcore-dsh-input.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    $incs -I"$PDP10_PREFIX/include" \
    "$base/daimos-edcore-dsh-input.c" \
    "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" \
    "$DAIMOS_REPO/userland/dsh/dsh_env.c" \
    "$DAIMOS_REPO/userland/edcore/edcore_s6.c" \
    "$DAIMOS_REPO/userland/edcore/edcore_line_s6.c" -o "$work/test"
"$work/test"
