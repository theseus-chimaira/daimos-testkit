#!/bin/sh
# Alias capacity and job lifecycle with the real DCS harness.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-sparse-live-v12.XXXXXX")
echo "Sparse state probes: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$work/probes" <<'PROBES'
probe alias-create
command ALIAS ZZ='ECHO ALIAS-V12'
end
probe alias-expand
command ZZ A B
line ^ALIAS-V12 A B$
end
probe alias-replace
command ALIAS ZZ='  ECHO   REPLACED  '
end
probe alias-replaced
command ZZ LAST
line ^REPLACED LAST$
end
probe alias-list
command ALIAS
line ^ZZ=  ECHO   REPLACED  $
end
probe alias-delete
command UNALIAS ZZ; ALIAS
not_contains ZZ=
end
probe alias-empty
command ALIAS ZZ=' '; ZZ; ECHO STATUS:$?
line ^STATUS:2$
end
probe alias-clean
command UNALIAS ZZ
end
probe alias-slot-1
command ALIAS Z1='ECHO SLOT1'
end
probe alias-slot-2
command ALIAS Z2='ECHO SLOT2'
end
probe alias-slot-3
command ALIAS Z3='ECHO SLOT3'
end
probe alias-slot-4
command ALIAS Z4='ECHO SLOT4'
end
probe alias-slot-5
command ALIAS Z5='ECHO SLOT5'
end
probe alias-slot-6
command ALIAS Z6='ECHO SLOT6'
end
probe alias-slot-7
command ALIAS Z7='ECHO SLOT7'
end
probe alias-slot-8
command ALIAS Z8='ECHO SLOT8'
end
probe alias-full
command ALIAS Z9='ECHO BAD'; ECHO STATUS:$?
line ^STATUS:1$
end
probe alias-full-replace
command ALIAS Z4='ECHO NEW4'; Z4
line ^NEW4$
end
probe alias-hole
command UNALIAS Z4; ALIAS Z9='ECHO SLOT9'; Z9
line ^SLOT9$
end
probe alias-release-1
command UNALIAS Z1
end
probe alias-release-2
command UNALIAS Z2
end
probe alias-release-3
command UNALIAS Z3
end
probe alias-release-5
command UNALIAS Z5
end
probe alias-release-6
command UNALIAS Z6
end
probe alias-release-7
command UNALIAS Z7
end
probe alias-release-8
command UNALIAS Z8
end
probe alias-release-9
command UNALIAS Z9
end
probe alias-all-released
command ALIAS
not_contains =
end
probe job-create
command FALSE &
contains %1
end
probe job-list
command JOBS
contains %1 DONE 1 FALSE
end
probe job-reclaim
command JOBS
not_contains %1
end
probe job-reuse
command TRUE &
contains %1
end
probe job-wait
command WAIT %1; ECHO STATUS:$?
line ^STATUS:0$
end
probe job-wait-reclaimed
command JOBS
not_contains %1
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$work/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
