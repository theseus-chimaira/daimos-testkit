#!/bin/sh
# Execute the production integer decoder at native PDP-6 word width.
set -eu
: "${KCC_HOST:?Set KCC_HOST to the freshly built candidate host compiler}"
: "${PDP10_PREFIX:?Set PDP10_PREFIX}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
src=${KCC_SOURCE:-$HOME/git/kcc}
kit=${PDP10_TESTKIT_REPO:-$HOME/git/pdp10-testkit}
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
w=$(mktemp -d "$TMPDIR/kcc-lex-native-v63l.XXXXXX")
echo "evidence: $w"
cp "$here/native-v63l.c" "$w/native-v63l.c"
for mode in O n; do
    "$KCC_HOST" -Pgnu99 -S -"$mode" -x=pdp6 -m=gas -I"$src/" \
        "$w/native-v63l.c" -o "$w/native-decoder-$mode.s" \
        > "$w/native-decoder-$mode.log" 2>&1
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode step --step-limit 3000000 --timeout 35 \
        --workdir "$w/decoder-$mode" --name decoder-v63l \
        --expect __test_exit=0 --expect failed_case=0 \
        "$kit/support/crt0-upstream-v1.s" "$w/native-decoder-$mode.s" \
        "$kit/support/exit-v1.s" "$kit/support/abort-v1.s"
done
