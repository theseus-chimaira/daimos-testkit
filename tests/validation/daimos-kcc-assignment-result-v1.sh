#!/bin/sh
set -eu
: "${PDP10_PREFIX:?}" "${KCC_SOURCE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
kcc=${KCC_TEST_COMPILER_V1:-$PDP10_PREFIX/bin/kcc}
work=$(mktemp -d "$TMPDIR/daimos-kcc-assignment-result-v1.XXXXXX")
trap 'echo "Evidence: $work"' EXIT
for cpu in pdp6 ka10; do
    for opt in -O -O0; do
        "$kcc" -Pgnu99 "$opt" -x="$cpu" -m=gas \
            -I"$KCC_SOURCE/self/include/" -H"$KCC_SOURCE/self/include/" \
            -S "$base/daimos-kcc-assignment-result-v1.c" -o "$work/$cpu$opt.s"
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit \
            --exec-mode step --step-limit 100000 --timeout 15 --start 1000 \
            --workdir "$work/$cpu$opt" --name assignment-result-v1 \
            --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$work/$cpu$opt.s"
    done
done
