#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-completion-host.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
shared="${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}"
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$shared"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
cc=${HOST_CC:-cc}
module="$DAIMOS_REPO/userland/dsh/dsh_complete.c"
"$cc" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" -DDSH_ENABLE_COMPLETION=1 -DU_LIBC_PACKED_ONLY "$base/daimos-dsh-completion.c" "$module" "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/libc/u.c" -o "$w/test"
"$w/test"
"$cc" -std=c99 -O2 $incs -I"$PDP10_PREFIX/include" -DDSH_ENABLE_COMPLETION=0 -c "$module" -o "$w/disabled.o"
test -z "$(nm "$w/disabled.o")"
echo 'DSH completion gate: no symbols with define=0 PASS'
