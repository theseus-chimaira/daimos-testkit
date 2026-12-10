#!/bin/sh
# Reuse the V44 completion fixture with the split SIXBIT translation units.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")/../host" && pwd)}
w=$(mktemp -d "$TMPDIR/dsh-s6-optional-test-v257.XXXXXX")
echo "V257 completion evidence: $w"
d=$DAIMOS_REPO/userland/dsh
lib=$DAIMOS_REPO/userland/libc
incs="-I$d -I$lib"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
cc=${HOST_CC:-cc}
# The historical reference contains both helpers in dsh_s6.c.
set -- "$d/dsh_s6.c"
if [ -f "$d/dsh_s6_text_v257.c" ]; then
    set -- "$@" "$d/dsh_s6_text_v257.c" "$d/dsh_s6_copy_v257.c"
fi
"$cc" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -I"$PDP10_PREFIX/include" -DDSH_ENABLE_COMPLETION=1 -DU_LIBC_PACKED_ONLY "$base/daimos-dsh-completion-20261207-v44.c" "$d/dsh_complete_v44.c" "$d/dsh_exec.c" "$@" "$lib/text.c" "$lib/u.c" -o "$w/test"
"$w/test"
