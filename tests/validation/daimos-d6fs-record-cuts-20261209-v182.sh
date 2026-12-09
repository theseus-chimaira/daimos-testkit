#!/bin/sh
# V172 whole-block interruption and fresh-boot readback suite.
# DAIMOS_REPO must be a V172-patched source snapshot. Prebuilt packaging
# is explicitly diagnostic and must use the source-matched compact shell.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}" "${EDCORE_DSH_BUNDLE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
TESTKIT=$(CDPATH= cd -- "$base/../.." && pwd)
export TESTKIT
w=$(mktemp -d "$TMPDIR/d6fs-record-cuts-v182.XXXXXXXX")
echo "Record cut evidence: $w"
export CUT_WORK=$w
mkdir "$w/source" "$w/cut-build-v182"
# Isolated source, never edit the production checkout or prebuilt media.
(cd "$DAIMOS_REPO" && tar --exclude=.git --exclude=build -cf - .) | tar -xf - -C "$w/source"
python3 "$TESTKIT/tools/fault/d6fs-record-cut-v182.py" "$DAIMOS_REPO/system/kernel/fs/d6fs_runtime.s" "$w/source/system/kernel/fs/d6fs_runtime.s"
make -s -j "${RECORD_BUILD_JOBS:-4}" -C "$w/source/system/boot/pdp6" "$w/cut-build-v182/kinit.block.words" \
 BUILD="$w/cut-build-v182" BOOT_PROFILE=full ROOT=disk COMPILER=kcc BOOT_CORE_WORDS=0300000 SIMH_CPU_KWORDS=96 PDP10_PREFIX="$PDP10_PREFIX" > "$w/build.log" 2>&1 || { tail -35 "$w/build.log"; exit 1; }
. "$base/../lib/daimos-native-witness-v182.sh"
record_witness_init_v182 "$w" kcc
record_witness_link_v182 "$base/daimos-d6fs-record-cut-20261209-v182.c" cut-v182
python3 - "$w/seed-v182.bin" <<'PY'
from pathlib import Path
import sys
Path(sys.argv[1]).write_bytes(b''.join((0o123456700000+i).to_bytes(8,'little') for i in range(124)))
PY
cp "$base/../lib/daimos-d6fs-repack-v183.mk" "$w/repack-v182.mk"
for relay in pty tcp; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror "$TESTKIT/tools/$relay-run-v1.c" -o "$w/$relay-v182"
done
# Cut/reboot each use distinct ports, so the former connection's TIME_WAIT
# cannot block the reboot relay. Use bounded parallelism (four guests max).
modes=${RECORD_CUT_MODES:-'ZERO MAP SUMMARY STAGE FIRST LAST PUBLISH'}
dcs=${RECORD_CUT_DCS_BASE:-32940}; ge=${RECORD_CUT_GE_BASE:-46940}
idx=0; pids=; running=0; result=0
for mode in $modes; do
    case "$mode" in ZERO|MAP|SUMMARY|STAGE|FIRST|LAST|PUBLISH) :;; *) exit 2;; esac
    sh "$base/../lib/daimos-d6fs-record-cut-case-v182.sh" "$mode" "$((dcs+2*idx))" "$((ge+2*idx))" "$((dcs+2*idx+1))" "$((ge+2*idx+1))" > "$w/$mode.log" 2>&1 &
    pids="$pids $!"; idx=$((idx+1)); running=$((running+1))
    if [ "$running" -eq 4 ]; then
        for pid in $pids; do wait "$pid" || result=1; done
        pids=; running=0
    fi
done
for pid in $pids; do wait "$pid" || result=1; done
for mode in $modes; do cat "$w/$mode.log"; done
exit "$result"
