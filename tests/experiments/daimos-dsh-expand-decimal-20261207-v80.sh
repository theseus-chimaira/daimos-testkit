#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-expand-decimal-v80.XXXXXX")
echo "Expansion evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
flags="-std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections"
cc=${HOST_CC:-cc}
"$cc" $flags $incs -Ddsh_expand_record=old_expand_record -Ddsh_var_scratch=old_var_scratch -c "$1" -o "$w/old.o"
"$cc" $flags $incs -Wl,--gc-sections "$base/daimos-dsh-expand-decimal-20261207-v80.c" "$2" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" "$w/old.o" -o "$w/test"
"$w/test"
