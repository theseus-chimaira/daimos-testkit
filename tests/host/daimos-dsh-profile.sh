#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-profile-host.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src=$DAIMOS_REPO/userland/dsh
incs="-I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for minimal in 0 1; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_MINIMAL_PROFILE=$minimal -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_COMPLETION=0 "$base/daimos-dsh-profile.c" "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$src/dsh_s6_text.c" "$src/dsh_lex.c" "$src/dsh_interactive.c" -o "$w/test-$minimal"
    "$w/test-$minimal"
done
