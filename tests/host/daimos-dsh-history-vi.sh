#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-history-vi.XXXXXX")
echo "History cache evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -ffunction-sections -fdata-sections -Wl,--gc-sections \
    $incs -I"$PDP10_PREFIX/include" \
    -DDSH_ENABLE_HISTORY=1 "$DAIMOS_REPO/userland/dsh/dsh_regex.c" \
    "$DAIMOS_REPO/userland/libregsix/regsix-comp.c" "$DAIMOS_REPO/userland/libregsix/regsix-exec.c" "$DAIMOS_REPO/userland/libregsix/regsix-boundary.c" \
    "$DAIMOS_REPO/userland/libregsix/regsix-capture.c" "$DAIMOS_REPO/userland/libregsix/regsix-expand.c" \
    "$base/daimos-dsh-history-vi.c" \
    "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" \
    "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/dsh/dsh_env.c" \
    "$DAIMOS_REPO/userland/edcore/edcore_s6.c" \
    "$DAIMOS_REPO/userland/edcore/edcore_line_s6.c" -o "$work/test"
"$work/test"
