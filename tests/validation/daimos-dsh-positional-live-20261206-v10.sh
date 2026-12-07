#!/bin/sh
# GCC DSH positional-frame regression; use the existing DCS image harness.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-positional-live-v10.XXXXXX")
echo "Positional probes: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$work/probes" <<'PROBES'
probe positional-startup
command DSH -C 'ECHO C:$0:$1:$2:$#' ONE TWO
line ^C:DSH:ONE:TWO:2$
end
probe positional-at
command DSH -C 'SHIFT; ECHO AT:$@:$#' ONE TWO THREE
line ^AT:TWO THREE:2$
end
probe positional-shift-all
command DSH -C 'SHIFT 2; ECHO EMPTY:$1:$#; SHIFT 0' ONE TWO
line ^EMPTY::0$
end
probe positional-shift-rejected
command DSH -C 'SHIFT 3; ECHO REJECT:$?:$1:$#' ONE TWO
line ^REJECT:1:ONE:2$
end
probe positional-define
command DEF F DO SHIFT; ECHO F:$0:$1:$# DONE
end
probe positional-call
command F A B C
line ^F:F:B:2$
end
probe positional-outer
command DEF G DO F A B; ECHO G:$1:$2:$# DONE
end
probe positional-nested
command G OUTER LAST
line ^F:F:B:1$
line ^G:OUTER:LAST:2$
end
probe positional-repeat
command F D E; G AGAIN LAST
line ^F:F:E:1$
line ^G:AGAIN:LAST:2$
end
probe positional-redefine
command DEF F DO SHIFT; ECHO NEW:$1:$# DONE
end
probe positional-redefined-call
command G OUTER LAST
line ^NEW:B:1$
line ^G:OUTER:LAST:2$
end
probe positional-source-file
command ECHO 'SHIFT; ECHO SRC:$1:$#' > /CONFIG/POSV10
end
probe positional-source-frame
command DSH -C 'SOURCE /CONFIG/POSV10 A B; ECHO OUT:$1:$2:$#' ONE TWO
line ^SRC:B:1$
line ^OUT:ONE:TWO:2$
end
probe positional-source-inherit
command DSH -C 'SOURCE /CONFIG/POSV10; ECHO OUT:$1:$2:$#' ONE TWO
line ^SRC:TWO:1$
line ^OUT:ONE:TWO:2$
end
probe positional-source-cleanup
command RM /CONFIG/POSV10
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$work/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
