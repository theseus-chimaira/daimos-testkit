#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-regex-host.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
d="$DAIMOS_REPO/userland/dsh"
lib="$DAIMOS_REPO/userland/libregsix"
incs="-I$d -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror $incs \
    "$base/daimos-dsh-regex.c" "$d/dsh_regex.c" "$base/../lib/host-s6.c" \
    "$lib/regsix-comp.c" "$lib/regsix-exec.c" "$lib/regsix-boundary.c" "$lib/regsix-capture.c" \
    "$lib/regsix-expand.c" -o "$w/test"
"$w/test"
