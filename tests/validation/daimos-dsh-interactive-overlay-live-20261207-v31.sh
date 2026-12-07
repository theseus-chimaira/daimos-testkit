#!/bin/sh
# Private D6FS fixture only: remove the optional file after the initial
# interactive DSH has loaded it, then prove script children still work.
set -eu
: "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}" "${EDCORE_DSH_BUNDLE:?}" "${EDCORE_DSH_INTERACTIVE_BUNDLE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-int-live-v31.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe create-script
command ECHO 'ECHO FILE:$1' > /CONFIG/INT31S
end
probe remove-optional
command RM /SYSTEM/DSHINT31; ECHO RMSTATUS:$?
line ^RMSTATUS:0$
end
probe script-command
command DSH -C 'ECHO COMMAND:$1' ONE
line ^COMMAND:ONE$
end
probe script-capture
command ECHO CAPTURE: $(ECHO CHILD)
line ^CAPTURE: CHILD$
end
probe script-file
command DSH /CONFIG/INT31S TWO
line ^FILE:TWO$
end
probe missing-interactive
command DSH; ECHO INTSTATUS:$?
line ^DSH: OVERLAY$
line ^INTSTATUS:2$
end
probe pinned-parent
command DEF F DO ECHO PARENT:$1 DONE; F THREE
line ^PARENT:THREE$
end
probe cleanup
command RM /CONFIG/INT31S
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
