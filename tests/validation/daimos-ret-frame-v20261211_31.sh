#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/ret-frame-v20261211_31.XXXXXX")
trap 'rm -rf "$w"' EXIT HUP INT TERM
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
for cpu in pdp6 ka10; do
 "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$cpu" --name "ret-frame-$cpu-v31" --expect __test_exit=0 "$self/daimos-test-crt0-v1.s" "$DAIMOS_REPO/system/kernel/core/ret.s" "$self/daimos-ret-frame-v20261211_31.s"
done
