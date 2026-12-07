#!/bin/sh
# Preserve DCS TX queue counters after the guest stops, before SIMH exits.
set -eu
: "${PDP10_PREFIX:?}"
[ "$#" -eq 1 ] || exit 2
simh=${DCS_STATS_SIMH:-$PDP10_PREFIX/bin/pdp6}
test -x "$simh"
input=$1
output=$(dirname "$input")/dcs-statistics-v40.ini
awk '
    /^[[:space:]]*go[[:space:]]+020[[:space:]]*$/ {
        print
        print "show dcs statistics"
        count++
        next
    }
    { print }
    END { if (count != 1) exit 2 }
' "$input" > "$output"
exec "$simh" "$output"
