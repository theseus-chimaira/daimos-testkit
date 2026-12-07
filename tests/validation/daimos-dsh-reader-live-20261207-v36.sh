#!/bin/sh
# Exercise all three packed script-input entry paths.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-reader-live-v36.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe script-create
command ECHO 'ECHO FIRST' > /CONFIG/R36SRC
end
probe script-empty
command ECHO '' >> /CONFIG/R36SRC
end
probe script-append
command ECHO 'FOR X IN A B C DO ECHO LOOP:$X DONE' >> /CONFIG/R36SRC
end
probe stdin-script
command DSH < /CONFIG/R36SRC
line ^FIRST$
line ^LOOP:A$
line ^LOOP:B$
line ^LOOP:C$
end
probe source-script
command SOURCE /CONFIG/R36SRC
line ^FIRST$
line ^LOOP:A$
line ^LOOP:B$
line ^LOOP:C$
end
probe file-script
command DSH /CONFIG/R36SRC
line ^FIRST$
line ^LOOP:A$
line ^LOOP:B$
line ^LOOP:C$
end
probe cleanup
command RM /CONFIG/R36SRC
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
