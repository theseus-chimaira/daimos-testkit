#!/bin/sh
# Targeted builtin dispatch, independent of the known pipeline blocker.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-builtin-live-v13.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe set
command SET BV VALUE; ECHO $BV
line ^VALUE$
end
probe unset
command UNSET BV; ECHO X$BV
line ^X$
end
probe export
command EXPORT BV=CHILD; DSH -C 'ECHO $BV'
line ^CHILD$
end
probe cd
command CD /CONFIG; PWD
line ^/CONFIG$
end
probe cd-back
command CD /; PWD
line ^/$
end
probe umask
command DSH -C 'UMASK 027; UMASK'
line ^027$
end
probe shift
command DSH -C 'SHIFT; ECHO $1:$#' ONE TWO
line ^TWO:1$
end
probe exit
command DSH -C 'EXIT 7'; ECHO STATUS:$?
line ^STATUS:7$
end
probe return
command DEF F DO RETURN 7 DONE; F; ECHO STATUS:$?
line ^STATUS:7$
end
probe alias
command ALIAS ZZ='ECHO BUILTIN'; ZZ
line ^BUILTIN$
end
probe unalias
command UNALIAS ZZ; ALIAS
not_contains ZZ=
end
probe source-file
command ECHO 'ECHO SOURCE-OK' > /CONFIG/BIV13
end
probe source
command SOURCE /CONFIG/BIV13
line ^SOURCE-OK$
end
probe dot
command . /CONFIG/BIV13
line ^SOURCE-OK$
end
probe cleanup
command RM /CONFIG/BIV13
end
probe bg
command BG; ECHO STATUS:$?
line ^STATUS:1$
end
probe fg
command FG; ECHO STATUS:$?
line ^STATUS:1$
end
probe jobs
command TRUE &
contains %1
end
probe wait
command WAIT %1; ECHO STATUS:$?
line ^STATUS:0$
end
probe jobs-empty
command JOBS
not_contains %1
end
probe unknown
command UNALIASX; ECHO STATUS:$?
line ^STATUS:127$
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
