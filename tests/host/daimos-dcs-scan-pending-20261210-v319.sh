#!/bin/sh
# Actual scanner function with an isolated PI bus. Retain the old-model
# failure and the premature stopped-state interrupt negative control.
set -eu
: "${SIMS_REPO:?}"
test "$#" -eq 3 || { echo 'usage: test OLD.c REJECTED.c FIXED.c' >&2; exit 2; }
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dcs-scan-pending-v319.XXXXXX")
echo "V319 scanner evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
n=0
for source in "$@"; do
    n=$((n+1))
    case "$n" in 1) expected=3;; 2) expected=1;; 3) expected=0;; esac
    "${HOST_CC:-cc}" -std=gnu99 -O2 -ffunction-sections -fdata-sections \
        -DPDP6=1 -DUSE_INT64 -I"$SIMS_REPO" -I"$SIMS_REPO/PDP10" \
        -c "$source" -o "$w/model-$n.o"
    "${HOST_CC:-cc}" -std=gnu99 -O2 -ffunction-sections -fdata-sections \
        -DPDP6=1 -DUSE_INT64 -I"$SIMS_REPO" -I"$SIMS_REPO/PDP10" \
        "$base/daimos-dcs-scan-pending-20261210-v319.c" "$w/model-$n.o" \
        -Wl,--gc-sections -o "$w/model-$n"
    rc=0; "$w/model-$n" || rc=$?
    printf 'model %s: exit=%s expected=%s\n' "$n" "$rc" "$expected" | tee -a "$w/results.log"
    test "$rc" -eq "$expected"
done
echo 'V319 scanner pending regression PASS'
