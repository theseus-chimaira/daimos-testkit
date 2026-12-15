#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${1:?baseline DSH source directory}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-charclass-host-v234.XXXXXX")
echo "V234 host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
d=$DAIMOS_REPO/userland/dsh
incs="-I$d -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
flags="-std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -DDSH_MINIMAL_PROFILE=1"
cc=${HOST_CC:-cc}
"$cc" $flags $incs -Ddsh_expand_record=old_expand_record -c "$1/dsh_env.c" -o "$w/old-env.o"
"$cc" $flags $incs -Ddsh_lex_next_v216=old_lex_next -c "$1/dsh_lex.c" -o "$w/old-lex.o"
"$cc" $flags $incs -Wl,--gc-sections "$base/daimos-dsh-charclass-20261209-v234.c" "$s6_test_source" "$d/dsh_lex.c" "$d/dsh_env.c" "$w/old-env.o" "$w/old-lex.o" -o "$w/test"
"$w/test"
