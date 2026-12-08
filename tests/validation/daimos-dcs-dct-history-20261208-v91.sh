#!/bin/sh
# SIMH wrapper for DCS/Type-136 preemption qualification.
# Preserve the final instruction history after GO returns, before EXIT.
# No guest memory, device configuration or boot code is changed.
set -eu
: "${PDP10_PREFIX:?}"
[ "$#" -eq 1 ] || exit 2
simh=${DSH_HISTORY_SIMH:-$PDP10_PREFIX/bin/pdp6}
test -x "$simh"
input=$1
output=$(dirname "$input")/dcs-dct-history-v91.ini
debug_file=$(dirname "$input")/dcs-dct-device-v91.log
history=${DSH_HISTORY_LENGTH:-8192}
breakpoint=${DSH_HISTORY_BREAKPOINT:-}
case "$history" in
    ''|*[!0-9]*) exit 2 ;;
esac
case "$breakpoint" in
    *[!0-7]*) exit 2 ;;
esac
[ "$history" -ge 64 ] && [ "$history" -le 5000000 ] || exit 2
awk -v debug="${DSH_HISTORY_DEVICE_DEBUG:-0}" -v logfile="$debug_file" \
    -v history="$history" -v breakpoint="$breakpoint" '
    /^[[:space:]]*go[[:space:]]+020[[:space:]]*$/ {
        print "set cpu history=" history
        if (debug == 1) {
            print "set debug \"" logfile "\""
            print "set dsk debug=CONI;CONO;DATAIO"
            print "set dct debug=CONI;CONO;DATAIO"
            print "set cpu debug=CONO;IRQ"
            print "set dcs debug=CONI;CONO;DATAIO"
        }
        # Optional fixture-specific breakpoint on the controller error leaf.
        # Save history before the failed request wakes its waiting owner.
        if (breakpoint != "")
            print "break " breakpoint ";show cpu history=" history ";continue"
        print
        print "show cpu history=" history
        print "examine 0-17"
        print "show dsk"
        print "show dcs statistics"
        count++
        next
    }
    { print }
    END { if (count != 1) exit 2 }
' "$input" > "$output"
exec "$simh" "$output"
