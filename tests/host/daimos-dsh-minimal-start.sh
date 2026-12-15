#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-minimal-start.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    $incs -I"$PDP10_PREFIX/include" \
    -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_COMPLETION=0 \
    "$base/daimos-dsh-minimal-start.c" \
    "$DAIMOS_REPO/userland/dsh/dsh_init.c" \
    "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" -o "$work/test"
"$work/test"
