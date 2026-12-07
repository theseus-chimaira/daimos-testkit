#!/bin/sh
# Native GCC RUN encoding and shared assignment/path scratch regression.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-run-packed-live-v14.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe set-equal
command SET BV=VALUE; ECHO $BV
line ^VALUE$
end
probe bare-assignment
command BV=NEW; ECHO $BV
line ^NEW$
end
probe set-list
command SET
line ^BV=NEW$
end
probe export-alignment-1
command EXPORT A=ABCDEFGHIJKLM; DSH -C 'ECHO $A'
line ^ABCDEFGHIJKLM$
end
probe export-alignment-2
command EXPORT AB=ABCDEFGHIJKLMNOPQRST; DSH -C 'ECHO $AB'
line ^ABCDEFGHIJKLMNOPQRST$
end
probe export-alignment-3
command EXPORT ABC=ABCDEFG; DSH -C 'ECHO $ABC'
line ^ABCDEFG$
end
probe export-alignment-4
command EXPORT ABCD=123456789012; DSH -C 'ECHO $ABCD'
line ^123456789012$
end
probe export-alignment-5
command EXPORT ABCDE=ABCDE; DSH -C 'ECHO $ABCDE'
line ^ABCDE$
end
probe export-alignment-0
command EXPORT ABCDEF=ABCDEFGHIJKLM; DSH -C 'ECHO $ABCDEF'
line ^ABCDEFGHIJKLM$
end
probe export-empty
command EXPORT ABCDE=; DSH -C 'ECHO X$ABCDE:Y'
line ^X:Y$
end
probe export-existing
command EXPORT BV; DSH -C 'ECHO $BV'
line ^NEW$
end
probe unset-vars
command UNSET A; UNSET AB; UNSET ABC; UNSET ABCD; UNSET ABCDE; UNSET ABCDEF; UNSET BV
end
probe path-save
command SET OLD $PATH
end
probe path-fallback
command SET PATH '/MISSING:/SYSTEM/EXEC/'; TRUE; ECHO STATUS:$?
line ^STATUS:0$
end
probe path-explicit
command /SYSTEM/EXEC/TRUE; ECHO STATUS:$?
line ^STATUS:0$
end
probe path-restore
command SET PATH $OLD; UNSET OLD; TRUE; ECHO STATUS:$?
line ^STATUS:0$
end
probe alias
command ALIAS ZZ='ECHO PACKED'; ZZ; UNALIAS ZZ
line ^PACKED$
end
probe not-found
command NOSUCHCMD; ECHO STATUS:$?
line ^STATUS:127$
end
probe nonexec-create
command ECHO DATA > /CONFIG/RUNV14
end
probe nonexec
command /CONFIG/RUNV14; ECHO STATUS:$?
line ^STATUS:126$
end
probe nonexec-remove
command RM /CONFIG/RUNV14
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
