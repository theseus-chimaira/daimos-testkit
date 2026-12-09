#!/bin/sh
# V172 contract and multi-process writer witness, compiled by selected compiler.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}" "${EDCORE_DSH_BUNDLE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/d6fs-record-guest-v179.XXXXXXXX")
echo "Record V179 witness evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
. "$base/../lib/daimos-native-witness-v182.sh"
record_witness_init_v182 "$w" "${RECORD_WITNESS_COMPILER:-kcc}"
record_witness_link_v182 "$base/daimos-d6fs-record-20261208-v172.c" contract
record_witness_link_v182 "$base/daimos-d6fs-record-concurrent-20261209-v179.c" concurrent
cat > "$w/probes" <<'PROBES'
probe record-contract
command /CONFIG/REC172W
line ^RECORD PASS$
end
probe record-concurrent
command /CONFIG/REC179W
line ^RECORD CONCURRENT PASS$
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES=$w/probes
export D6FS_EXTRA_ARGS="-f /CONFIG/REC172W:$w/contract.dxr:555:dxr -f /CONFIG/REC179W:$w/concurrent.dxr:555:dxr"
sh "$base/daimos-edcore-dsh-live-20261206-v4.sh" "${CATCH_KERNEL_COMPILER:-kcc}" off 96
