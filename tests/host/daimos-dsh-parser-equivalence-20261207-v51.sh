#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
ast_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/retired-daimos/userland/dsh" && pwd)/dsh_parse.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_V50_SOURCE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-parser-equivalence-v51.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
flags="-std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections"
cc=${HOST_CC:-cc}
"$cc" $flags $incs -I"$PDP10_PREFIX/include" -Ddsh_lex_s6_line=old_lex -c "$DSH_V50_SOURCE/dsh_lex-v50.c" -o "$w/old-lex.o"
# V54 retains the exact eight-word layout but names the operands as
# an array. Adapt only field spellings; the old parser logic is unchanged.
sed -e 's/->left/->child[DSH_CHILD_LEFT]/g' -e 's/\.left/\.child[DSH_CHILD_LEFT]/g' \
    -e 's/->right/->child[DSH_CHILD_RIGHT]/g' -e 's/\.right/\.child[DSH_CHILD_RIGHT]/g' \
    -e 's/tail\.extra/child[DSH_CHILD_EXTRA]/g' -e 's/tail\.flags/child[DSH_NODE_FLAGS]/g' \
    "$DSH_V50_SOURCE/dsh_parse-v50.c" > "$w/old-parse-v54.c"
"$cc" $flags $incs -I"$PDP10_PREFIX/include" -Ddsh_parse_tokens_diag=old_parse -Ddsh_parse_tokens=old_parse_plain -Ddsh_node_clear=old_node_clear -Ddsh_parse_diag_clear=old_diag_clear -c "$w/old-parse-v54.c" -o "$w/old-parse.o"
"$cc" $flags $incs -I"$PDP10_PREFIX/include" -Wl,--gc-sections "$base/daimos-dsh-parser-equivalence-20261207-v51.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$ast_test_source" "$s6_test_source" "$w/old-lex.o" "$w/old-parse.o" -o "$w/test"
"$w/test"
