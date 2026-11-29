#!/bin/sh
set -eu
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
: "${KCC_BASE_HOST:?set v64g hosted KCC}"
: "${KCC_HOST:?set corrected hosted KCC}"
: "${PDP10_TESTKIT:=$HOME/git/pdp10-testkit}"
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/kcc-return-test-v64h.XXXXXX")
echo "Evidence: $w"
cp "$src/return-v64h.c" "$w/return.c"
s="$PDP10_TESTKIT/support"
for v in old new; do
    if test "$v" = old; then cc="$KCC_BASE_HOST"; expected=1
    else cc="$KCC_HOST"; expected=0
    fi
    "$cc" -Pgnu99 -O -x=pdp6 -m=gas -S "$w/return.c" -o "$w/$v.s" >"$w/$v-build.log" 2>&1
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode step --step-limit 3000000 --timeout 35 \
        --workdir "$w/$v" --name return-v64h --expect __test_exit="$expected" \
        "$s/crt0-upstream-v1.s" "$w/$v.s" "$s/exit-v1.s" "$s/abort-v1.s" >"$w/$v.log" 2>&1
    cat "$w/$v.log"
done
