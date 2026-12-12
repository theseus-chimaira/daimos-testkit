#!/bin/sh
# Execute the actual fs_mres BACKING instructions on PDP-6 via p10run.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/daimos-volume-native-v664.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
{
    printf '%s\n' '.text' '.globl volume_tail_configure' \
        '.globl device_range_configure' '.globl backstore_read' \
        '.globl backstore_write' '.globl blockset_runtime_service_call'
    if test -f "$DAIMOS_REPO/system/kernel/storage/backstore_io_v20261210_8.s"; then
        # Link the actual unbound gateways and MRES leaves, then patch the
        # real tail instructions in the test before the original cases.
        python3 - "$DAIMOS_REPO/system/kernel" <<'PYASM'
from pathlib import Path
import sys
k=Path(sys.argv[1]); s=(k/'fs/fs_mres.s').read_text()
a=s.index('blockset_direct_configure:'); b=s.index('blockset_tail_blocks:')
print(s[a:b])
print((k/'storage/backstore_io_v20261210_8.s').read_text())
PYASM
    else
        sed -n '/^; Legacy configuration entry:/,/^; Register provider ABI/p' \
            "$DAIMOS_REPO/system/kernel/fs/fs_mres.s" | sed '$d'
    fi
    # The transfer may fail-stop if active or owned; this fixture keeps
    # both state words clear and supplies the real terminal leaf.
    printf '.bss\n.globl backstore_enabled\n.globl backstore_blocks_used\nbackstore_enabled: .block 1\nbackstore_blocks_used: .block 1\n.text\n.globl kcore_critical_device_lost_v1515\n'
    sed -n '/^kcore_critical_device_lost_v1515:$/,$p' \
        "$DAIMOS_REPO/system/kernel/proc/proc_storage_runtime_v30.s"
    printf '%s\n' '.bss' '.globl device_region_map' '.globl volume_data_blocks' \
        '.globl backing_region_count' 'device_region_map: .block 1' \
        'volume_data_blocks: .block 1' 'backing_region_count: .block 1'
} > "$work/gateway.s"
fixture="$self/daimos-volume-mapper-native-v664.s"
if test -f "$DAIMOS_REPO/system/kernel/storage/backstore_io_v20261210_8.s"; then
    # Actual fixed unbound calls must refuse I/O without touching hardware.
    # The wrapper then applies exactly the MINIT RH patch and runs the
    # original direct DEVICE and missing VOLUME cases.
    sed -e 's/\<main\>/mapped_cases_v664/g' "$fixture" > "$work/fixture.s"
    cat >> "$work/fixture.s" <<'ASM'
        .text
        .globl main
main:
        movei 1,0
        movei 2,1
        movei 3,__buffer
        pushj 17,backstore_read
        came 1,[-1]
        jrst v664_unbound_bad
        movei 1,0
        movei 2,1
        movei 3,__buffer
        pushj 17,backstore_write
        came 1,[-1]
        jrst v664_unbound_bad
        setz 2,
        pushj 17,backstore_read
        jumpn 1,v664_unbound_bad
        setz 2,
        pushj 17,backstore_write
        jumpn 1,v664_unbound_bad
        skipn __device_calls
        jrst v664_bind
v664_unbound_bad:
        movei 1,4
        popj 17,
v664_bind:
        movei 1,backstore_mres_read_v20261210_8
        hrrm 1,backstore_read
        movei 1,backstore_mres_write_v20261210_8
        hrrm 1,backstore_write
        jrst mapped_cases_v664
ASM
    fixture="$work/fixture.s"
fi
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
    --start 1000 --step-limit 100000 --timeout 20 \
    --workdir "$work/run" --name daimos-volume-mapper-native-v664 \
    --expect __test_exit=0 \
    "$self/daimos-test-crt0-v1.s" "$work/gateway.s" \
    "$DAIMOS_REPO/system/kernel/core/ret.s" \
    "$fixture" > "$work/result.log" 2>&1 || {
        tail -35 "$work/result.log" >&2; exit 1;
    }
echo 'daimos-volume-mapper-native-v664: PASS'
