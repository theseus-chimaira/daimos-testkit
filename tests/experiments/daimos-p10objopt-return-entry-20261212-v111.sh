#!/bin/sh
# Test the actual V111 generated helper, not a separately copied body.
set -eu
: "${PDP10_PREFIX:?}"
[ "$#" -eq 1 ] || { echo "usage: $0 generated-helper.s" >&2; exit 2; }
helper=$1
case "$helper" in /*) ;; *) helper=$PWD/$helper;; esac
test -f "$helper"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/p10objopt-return-entry-test-v111.XXXXXX")
echo "V111 native evidence: $work"
for cpu in pdp6 ka10; do
    "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit \
        --exec-mode step --start 1000 --step-limit 100000 --timeout 20 \
        --workdir "$work/$cpu" --name "return-entry-v111-$cpu" \
        --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" \
        "$base/daimos-p10objopt-return-entry-20261212-v111.s" "$helper"
done
