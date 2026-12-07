#!/bin/sh
# Force both short and wide RUN requests without exceeding line limits.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-run-wide-v37.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe set-long
command SET A ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01
end
probe wide-args
command DSH -C 'ECHO $1; ECHO $4' $A $A $A $A
line ^ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01$
end
probe wide-with-export
command EXPORT A; DSH -C 'ECHO $A; ECHO $4' $A $A $A $A
line ^ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01$
end
probe oversized-run
command DSH -C 'ECHO SHOULD-NOT-RUN' $A $A $A $A $A $A $A $A $A $A $A $A $A $A $A $A; ECHO STATUS:$?
line ^STATUS:2$
end
probe cleanup
command UNSET A; TRUE; ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
