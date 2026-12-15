#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?set DAIMOS_REPO}" "${PDP10_PREFIX:?}"
: "${TMPDIR:=$HOME/tmp}"
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
bin="$TMPDIR/daimos-dsh-positional-expansion-$$"
trap 'rm -f "$bin"' EXIT HUP INT TERM
for minimal in 0 1; do
 "${HOST_CC:-cc}" -std=c99 -DDSH_MINIMAL_PROFILE="$minimal" -O2 -Wall -Wextra -ffunction-sections -fdata-sections \
 -Wl,--gc-sections \
 -I"$PDP10_PREFIX/include" -I"$DAIMOS_REPO/userland/dsh" -I"$DAIMOS_REPO/userland/libc" \
 -I"$DAIMOS_REPO/system/kernel/core" -I"$DAIMOS_REPO/system/kernel/fs" \
 -I"$DAIMOS_REPO/system/kernel/storage" -I"$DAIMOS_REPO/system/kernel/mm" \
 -I"$DAIMOS_REPO/system/kernel/drivers" -I"$DAIMOS_REPO/system/kernel/modules" \
 -I"$DAIMOS_REPO/system/kernel/proc" -I"$DAIMOS_REPO/system/kernel/boot" \
 "$base/daimos-dsh-positional-expansion.c" \
 "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" \
 "$DAIMOS_REPO/userland/dsh/dsh_env.c" -o "$bin"
 "$bin"
done
