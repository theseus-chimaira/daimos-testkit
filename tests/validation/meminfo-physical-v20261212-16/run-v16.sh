#!/bin/sh
# Link the production MEMINFO implementation, no extracted replacement.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/meminfo-physical-native-v16.XXXXXX")
echo "MEMINFO evidence: $w"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
for pair in pdp6:simh pdp6:aap ka10:simh; do
    machine=${pair%:*}; emu=${pair#*:}; mode=go
    [ "$emu" != aap ] || mode=step
    p10run --machine "$machine" --emulator "$emu" --mode deposit \
        --exec-mode "$mode" --step-limit 15000000 --start 1000 --timeout 30 \
        --workdir "$w/$machine-$emu" --name meminfo-physical-v16 \
        --expect __test_exit=0 "$here/../daimos-test-crt0-v1.s" \
        "$DAIMOS_REPO/system/kernel/core/ret.s" \
        "$DAIMOS_REPO/system/kernel/proc/syscall_info.s" "$here/test-v16.s"
done
echo 'PASS physical MEMINFO resident/packed/restore/empty native cases'
