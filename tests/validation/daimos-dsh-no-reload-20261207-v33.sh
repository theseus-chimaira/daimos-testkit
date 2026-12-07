#!/bin/sh
# Same interactive process, repeated parser/executor and nested SOURCE.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-no-reload-probes-v33.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe source-inner
command ECHO 'FOR X IN A B C DO ECHO INNER:$X DONE' > /CONFIG/NR33IN
end
probe source-outer
command ECHO 'SOURCE /CONFIG/NR33IN; ECHO OUTER' > /CONFIG/NR33OUT
end
probe function-define
command DEF F DO SOURCE /CONFIG/NR33OUT; ECHO FUNCTION:$1 DONE
end
PROBES
n=1
while [ "$n" -le 12 ]; do
    cat >> "$w/probes" <<PROBES
probe repeat-$n
command F $n; ECHO REPEAT:$n
line ^INNER:A\$
line ^INNER:B\$
line ^INNER:C\$
line ^OUTER\$
line ^FUNCTION:$n\$
line ^REPEAT:$n\$
end
PROBES
    n=$((n+1))
done
cat >> "$w/probes" <<'PROBES'
probe worker-command
command DSH -C 'ECHO NEW-WORKER'
line ^NEW-WORKER$
end
probe worker-capture
command ECHO $(ECHO CAPTURE-WORKER)
line ^CAPTURE-WORKER$
end
probe worker-file
command DSH /CONFIG/NR33IN
line ^INNER:A$
line ^INNER:B$
line ^INNER:C$
end
probe after-workers
command F FINAL
line ^FUNCTION:FINAL$
end
probe cleanup
command RM /CONFIG/NR33IN /CONFIG/NR33OUT
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
