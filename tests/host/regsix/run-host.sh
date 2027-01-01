#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/regsix-host.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libregsix"
"${HOST_CC:-cc}" -std=c89 -pedantic -Wall -Wextra -Werror -O2 \
    -I"$lib" -I"$DAIMOS_REPO/system/kernel/core" \
    "$here/test-regsix.c" "$here/s6-find-host.c" "$lib/regsix-comp.c" "$lib/regsix-exec.c" "$lib/regsix-boundary.c" "$lib/regsix-capture.c" "$lib/regsix-glob.c" "$lib/regsix-expand.c" -o "$w/test"
"$w/test"
echo 'REGSIX host PASS'
