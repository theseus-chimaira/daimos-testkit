#!/bin/sh
# Real disconnected-line readiness and old-model bounded timeout control.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DCS_FIXED_SIMH:?}" "${DCS_CONTROL_SIMH:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
w=$(mktemp -d "$TMPDIR/daimos-dcs-tx-state-v40.XXXXXX")
echo "DCS TX state v40 evidence: $w"
{
    printf '.text\n.globl dcs_putchar\n'
    sed -n '/^dcs_putchar:$/,/^[[:space:]]*\.bss$/p' \
        "$DAIMOS_REPO/system/kernel/drivers/dcs_io.s" | sed '$d'
    sed -n '/^kret_zero:$/,/^kret_one:$/p; /^kret_neg1:$/,/^kret_busy:$/p; /^kret_neg2:$/,/^kret_neg4:$/p' \
        "$DAIMOS_REPO/system/kernel/core/ret.s" | sed '/^kret_one:$/d; /^kret_busy:$/d; /^kret_neg4:$/d'
} > "$w/leaf.s"
run()
{
    name=$1
    simulator=$2
    status=$3
    printf '.data\n.globl expected_tx\nexpected_tx: .word %s\n' "$status" > "$w/$name.s"
    SIMH_PDP6="$simulator" "$PDP10_PREFIX/bin/p10run" --machine pdp6 \
        --emulator simh --mode deposit --exec-mode go --start 1000 \
        --timeout 30 --set 'set dcs enabled' --set 'set dcs lines=8' \
        --workdir "$w/run-$name" --name "dcs-tx-state-v40-$name" \
        --expect __test_exit=0 "$self/daimos-test-crt0-v1.s" \
        "$self/daimos-dcs-tx-state-20261207-v40.s" "$w/leaf.s" "$w/$name.s" \
        > "$w/$name.log" 2>&1 || { tail -40 "$w/$name.log"; return 1; }
}
run fixed "$DCS_FIXED_SIMH" 0
run old-model "$DCS_CONTROL_SIMH" -2
echo 'DCS TX v40: disconnected/unconfigured lines, bounded timeout, invalid line and PI restore PASS'
