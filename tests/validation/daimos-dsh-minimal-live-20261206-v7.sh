#!/bin/sh
# Same real-DCS harness, no editor/History/Completion or optional helper.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-minimal-live-v7.XXXXXX")
echo "Minimal profile live probes: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$work/probes" <<'PROBES'
probe if
command IF TRUE THEN ECHO MIN-IF ELSE ECHO BAD FI
line ^MIN-IF$
end
probe for
command FOR I IN A B DO ECHO MIN-$I DONE
line ^MIN-B$
end
probe case
command CASE A IN WHEN A DO ECHO MIN-CASE ESAC
line ^MIN-CASE$
end
probe command-start
command DSH -C 'ECHO MIN-C'
line ^MIN-C$
end
probe substitution
command ECHO $(ECHO MIN-SUB)
line ^MIN-SUB$
end
probe pipe
command ECHO MIN-PIPE ! CAT
line ^MIN-PIPE$
end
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
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$work/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
