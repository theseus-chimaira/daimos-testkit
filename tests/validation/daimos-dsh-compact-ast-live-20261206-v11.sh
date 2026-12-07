#!/bin/sh
# Same real-DCS probes for baseline and compact AST, with private images.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-ast-live-v11.XXXXXX")
echo "Compact AST probes: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$work/probes" <<'PROBES'
probe redirect-write
command ECHO DIRECT > /CONFIG/ASTV11
end
probe redirect-read
command CAT < /CONFIG/ASTV11
line ^DIRECT$
end
probe redirect-def
command DEF F DO ECHO STORED > /CONFIG/ASTV11 DONE
end
probe redirect-function
command F
end
probe redirect-function-check
command CAT /CONFIG/ASTV11
line ^STORED$
end
probe redirect-redefine
command DEF F DO ECHO AGAIN >> /CONFIG/ASTV11 DONE
end
probe redirect-append
command F
end
probe redirect-append-check
command CAT /CONFIG/ASTV11
line ^STORED$
line ^AGAIN$
end
probe redirect-both
command DEF G DO CAT < /CONFIG/ASTV11 > /CONFIG/ASTV12 DONE
end
probe redirect-both-call
command G
end
probe redirect-both-check
command CAT /CONFIG/ASTV12
line ^STORED$
line ^AGAIN$
end
probe redirect-cleanup
command RM /CONFIG/ASTV11 /CONFIG/ASTV12
end
probe multiline-source-create
command ECHO 'IF TRUE THEN' > /CONFIG/ASTSRC
end
probe multiline-source-blank
command ECHO '' >> /CONFIG/ASTSRC
end
probe multiline-source-body
command ECHO 'ECHO AST-MULTI' >> /CONFIG/ASTSRC
end
probe multiline-source-close
command ECHO 'FI' >> /CONFIG/ASTSRC
end
probe multiline-source-run
command SOURCE /CONFIG/ASTSRC
line ^AST-MULTI$
end
probe multiline-source-remove
command RM /CONFIG/ASTSRC
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$work/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
