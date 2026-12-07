#!/bin/sh
# Isolate stored functions from the independently failing pipeline probe.
# The common harness accepts a prebuilt kernel, GCC DSH and DSHOVL02.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-overlay-functions-v8.XXXXXX")
echo "Function probes: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$work/probes" <<'PROBES'
probe define-f
command DEF F DO ECHO MIN-$1 DONE
end
probe call-f
command F FIRST
line ^MIN-FIRST$
end
probe define-g
command DEF G DO ECHO MIN-SECOND DONE
end
probe call-g
command G
line ^MIN-SECOND$
end
probe redefine-f
command DEF F DO ECHO NEW-$1 DONE
end
probe call-both
command F AGAIN; G
line ^NEW-AGAIN$
line ^MIN-SECOND$
end
probe loop
command FOR I IN A B C DO ECHO LOOP-$I DONE
line ^LOOP-C$
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$work/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
