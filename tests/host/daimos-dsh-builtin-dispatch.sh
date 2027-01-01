#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
ast_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/retired-daimos/userland/dsh" && pwd)/dsh_parse.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-dispatch-host.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for minimal in 0 1; do
"${HOST_CC:-cc}" -std=c99 -DDSH_MINIMAL_PROFILE="$minimal" -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" "$base/daimos-dsh-builtin-dispatch.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$ast_test_source" "$s6_test_source" -o "$w/test"
"$w/test"
done
