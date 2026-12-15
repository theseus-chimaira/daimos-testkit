#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_V52_SOURCE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-expand-equivalence-v53.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
flags="-std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections"
cc=${HOST_CC:-cc}
"$cc" $flags $incs -Ddsh_expand_mask=old_expand_mask -Ddsh_expand_quoted=old_expand_quoted -Ddsh_var_scratch=old_var_scratch -c "$DSH_V52_SOURCE/dsh_env.c" -o "$w/old.o"
"$cc" $flags $incs -Wl,--gc-sections "$base/daimos-dsh-record-expand-equivalence-20261207-v53.c" "$DAIMOS_REPO/userland/dsh/dsh_env.c" "$s6_test_source" "$w/old.o" -o "$w/test"
"$w/test"
