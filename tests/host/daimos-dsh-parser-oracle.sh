#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-parser-oracle.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for minimal in 1 0; do
    echo "DSH parser oracle: minimal=$minimal; evidence $w"
    "${HOST_CC:-cc}" -std=c99 -DDSH_MINIMAL_PROFILE="$minimal" -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" "$base/daimos-dsh-parser-oracle.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$DAIMOS_REPO/userland/dsh/dsh_postfix_parse.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$base/daimos-dsh-lexer-reference.c" "$base/daimos-dsh-postfix-reference.c" "$base/../fixtures/retired-daimos/userland/dsh/dsh_parse.c" "$s6_test_source" -o "$w/test-$minimal"
    "$w/test-$minimal"
done
