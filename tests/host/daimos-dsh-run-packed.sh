#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-run-host.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
EXTRA_FLAGS=" -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_HISTORY=0"
for profile in 0:0 0:1 1:0; do
    minimal=${profile%:*}
    completion=${profile#*:}
    echo "RUN/EXEC minimal=$minimal completion=$completion; evidence $w"
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" $EXTRA_FLAGS -DDSH_ENABLE_COMPLETION="$completion" -DDSH_MINIMAL_PROFILE="$minimal" "$base/daimos-dsh-run-packed.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" -o "$w/test-$minimal-$completion"
    "$w/test-$minimal-$completion"
done
