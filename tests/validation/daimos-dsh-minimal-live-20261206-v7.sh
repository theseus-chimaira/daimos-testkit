#!/bin/sh
# Same real-DCS harness, no editor/History/Completion or optional helper.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-minimal-live-v7.XXXXXX")
echo "Minimal profile live probes: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
# The PATH probe restores its exported status before testing child shells.
cat > "$work/probes" <<'PROBES'
probe if
command IF TRUE THEN ECHO MIN-IF ELSE ECHO BAD FI
line ^MIN-IF$
end
probe for
command FOR I IN A B DO ECHO MIN-$I DONE
line ^MIN-A$
line ^MIN-B$
end
probe while
command I=A; WHILE TEST $I = A DO ECHO MIN-WHILE; I=B DONE
line ^MIN-WHILE$
end
probe until
command I=A; UNTIL TEST $I = B DO ECHO MIN-UNTIL; I=B DONE
line ^MIN-UNTIL$
end
probe loop-break
command WHILE TRUE DO BREAK DONE; ECHO MIN-BREAK
line ^MIN-BREAK$
end
probe loop-continue
command FOR I IN A B DO CONTINUE; ECHO MIN-BAD DONE; ECHO MIN-CONTINUE
line ^MIN-CONTINUE$
not_line ^MIN-BAD$
end
probe read-record
command ECHO ' A B C ' > /CONFIG/DSHREAD; READ RA RB < /CONFIG/DSHREAD; ECHO MIN-READ:$RA/$RB
line ^MIN-READ:A/B C$
end
probe read-clean
command RM /CONFIG/DSHREAD
end
probe path-search
command SAVEDPATH=$PATH; PATH=/NOEXEC::/SYSTEM/EXEC; TRUE; ECHO MIN-PATH:$?; EXPORT PATH=$SAVEDPATH
line ^MIN-PATH:0$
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
