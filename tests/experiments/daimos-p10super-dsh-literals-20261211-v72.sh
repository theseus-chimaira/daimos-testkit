#!/bin/sh
# V72 shared literal regression, actual resident pool object source.
set -eu
: "${PDP10_PREFIX:?}" "${V72_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
for cpu in pdp6 ka10; do
    "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --emulator simh --mode deposit --exec-mode step --start 1000 --step-limit 1000000 --timeout 40 --workdir "$V72_WORK/test-$cpu" --name "dsh-literals-v72-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$base/daimos-p10super-dsh-literals-20261211-v72.s" "$V72_WORK/pool/29-literal-v72.s"
done
