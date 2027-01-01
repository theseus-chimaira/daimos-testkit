#!/bin/sh
# Current executor fixtures: argument expansion, sparse state and cleanup.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-executor-host.XXXXXX")
echo "DSH executor host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
ref="$base/../fixtures/native-c-reference"
d="$DAIMOS_REPO/userland/dsh"
incs="-I$d -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for minimal in 0 1; do
    for fixture in expand sparse-state cleanup; do
        set --
        if [ "$fixture" = expand ]; then set -- "$d/dsh_env.c"; fi
        echo "DSH $fixture minimal=$minimal"
        "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra \
            -ffunction-sections -fdata-sections -Wl,--gc-sections $incs \
            -DDSH_MINIMAL_PROFILE="$minimal" -DDSH_ENABLE_EDITOR=0 \
            -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_COMPLETION=0 \
            "$base/daimos-dsh-$fixture.c" "$d/dsh_lex.c" \
            "$ref/dsh_s6_test.c" "$ref/dsh_s6_copy.c" \
            "$base/../lib/host-s6.c" "$d/dsh_s6_text.c" "$DAIMOS_REPO/userland/libregsix/regsix-glob.c" "$@" \
            -o "$w/$fixture-$minimal"
        "$w/$fixture-$minimal"
    done
done
