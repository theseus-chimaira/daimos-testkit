#!/bin/sh
set -eu
: "${KCC_HOST:?set KCC_HOST to integrated hosted compiler}"
: "${PDP10_PREFIX:?set PDP10_PREFIX to installed tools}"
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
support=${PDP10_TESTKIT_REPO:-$HOME/git/pdp10-testkit}/support
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/kcc-abi-targets-v64n.XXXXXX")
echo "evidence: $work"
for target in ka10 ki10; do
    "$KCC_HOST" -Pgnu99 -O -x="$target" -m=gas -S \
        "$here/fixture-v64n.c" -o "$work/$target.s"
    "$PDP10_PREFIX/bin/p10run" --machine "$target" --mode deposit \
        --exec-mode step --step-limit 100000 --timeout 20 \
        --workdir "$work/$target-guest" --name "abi-$target-v64n" \
        --expect __test_exit=0 "$support/crt0-upstream-v1.s" \
        "$work/$target.s" "$support/exit-v1.s" "$support/abort-v1.s"
done
