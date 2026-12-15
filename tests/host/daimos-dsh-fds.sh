#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-fds-host.XXXXXX")
echo "FD host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for minimal in 0 1; do
    echo "FD ownership minimal=$minimal"
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-fds.c" -DDSH_MINIMAL_PROFILE="$minimal" -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_COMPLETION=0 "$s6_test_source" "$base/../lib/host-s6.c" "${s6_test_source%/*}/dsh_s6_copy.c" "$DAIMOS_REPO/userland/dsh/dsh_s6_text.c" -o "$w/test-$minimal"
    "$w/test-$minimal"
done
