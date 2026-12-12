#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${TMPDIR:?}"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
k="$DAIMOS_REPO/system/kernel"
work=$(mktemp -d "$TMPDIR/daimos-badmap-staging-v20261210_3.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
sed -n '/^blockset_boot_badmap_count(void)/,$p' "$k/storage/blockset_boot.c" | sed '$d' > "$work/body.c"
{ printf 'unsigned int\n'; cat "$work/body.c"; } > "$work/actual-badmap-v20261210_3.c"
${HOST_CC:-cc} -std=c99 -O2 -Wall -Wextra -Werror \
    -I"$work" -I"$k/core" -I"$k/storage" \
    "$here/daimos-badmap-staging-v20261210_3.c" -o "$work/test"
"$work/test"
