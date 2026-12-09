#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-completion-host-v44.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
cc=${HOST_CC:-cc}
module="$DAIMOS_REPO/userland/dsh/dsh_complete_v44.c"
"$cc" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" -DDSH_ENABLE_COMPLETION=1 -DU_LIBC_PACKED_ONLY "$base/daimos-dsh-completion-20261207-v44.c" "$module" "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/libc/u.c" -o "$w/test"
"$w/test"
"$cc" -std=c99 -O2 $incs -I"$PDP10_PREFIX/include" -DDSH_ENABLE_COMPLETION=0 -c "$module" -o "$w/disabled.o"
test -z "$(nm "$w/disabled.o")"
echo 'DSH completion gate: no symbols with define=0 PASS'
