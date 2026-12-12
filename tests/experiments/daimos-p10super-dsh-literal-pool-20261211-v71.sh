#!/bin/sh
# Reuse the V127 native option scanner fixture with the actual V71c pool.
set -eu
: "${PDP10_PREFIX:?}" "${V70_WORK:?}" "${V71_WORK:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")/../validation" && pwd)
for v in reference pooled; do
    case $v in
        reference) set -- "$V70_WORK/s6_getopt_pdp6_v297-candidate-v70.s";;
        pooled) set -- "$V71_WORK/pool-v71c/19-s6_getopt_pdp6_v297-candidate-v70.s" "$V71_WORK/pool-v71c/29-p10frame_helpers_v300.s";;
    esac
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --emulator simh --mode deposit --exec-mode step --start 1000 --step-limit 15000000 --timeout 90 --workdir "$V71_WORK/test-getopt-$v-$cpu" --name "dsh-v71-getopt-$v-$cpu" --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$V70_WORK/getopt-test-v70.s" "$@"
    done
done
