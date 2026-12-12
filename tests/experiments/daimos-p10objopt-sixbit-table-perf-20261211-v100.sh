#!/bin/sh
# Same compiled V71/V74 curated fixture for each pointer implementation.
set -eu
: "${PDP10_PREFIX:?}" "${V100_WORK:?}" "${V99_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation=$base/../validation
w=$V100_WORK/native
for fixture in range uint; do
 case $fixture in range) stem=s6_find-v1;; uint) stem=s6_uint-v1;; esac
 for variant in exact-full modular-rh table; do
  case $variant in table) set -- "$V100_WORK/$stem-modular-rh-v99-table-v100.s" "$V100_WORK/sixbit-table-v100.s";; *) set -- "$V99_WORK/$stem/$stem-$variant-v99.s";; esac
  if [ "$fixture" = range ]; then set -- "$@" "$DAIMOS_REPO/userland/libc/s6_slice-v1.s"; fi
  n=perf-$fixture-$variant
  P10PERF_AAP_V3=1 p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 150000000 --timeout 120 --workdir "$w/$n" --name "table-v100-$n" --expect __test_exit=0 "$validation/daimos-test-crt0-v1.s" "$w/$fixture.s" "$@"
  p10perf report --json "$w/$n/table-v100-$n.report.txt" > "$w/$n.json"
 done
 done
