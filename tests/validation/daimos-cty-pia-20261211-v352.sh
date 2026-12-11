#!/bin/sh
# Same real CTY IOT sequence in original and corrected simulators.
set -eu
: "${PDP10_PREFIX:?}" "${CTY_CONTROL_SIMH:?}" "${CTY_FIXED_SIMH:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/cty-pia-test-v352.XXXXXX")
echo "CTY PIA evidence: $work"
for name in control candidate; do
    case "$name" in
        control) sim=$CTY_CONTROL_SIMH; result=3;;
        candidate) sim=$CTY_FIXED_SIMH; result=0;;
    esac
    SIMH_PDP6="$sim" "$PDP10_PREFIX/bin/p10run" --machine pdp6 \
        --emulator simh --mode deposit --exec-mode go --start 1000 \
        --timeout 20 --workdir "$work/$name" --name "cty-pia-v352-$name" \
        --expect "__test_exit=$result" "$self/daimos-test-crt0-v1.s" \
        "$self/daimos-cty-pia-20261211-v352.s" > "$work/$name.log" 2>&1 || {
            cat "$work/$name.log"; exit 1;
        }
    echo "PASS $name expected-exit=$result"
done
