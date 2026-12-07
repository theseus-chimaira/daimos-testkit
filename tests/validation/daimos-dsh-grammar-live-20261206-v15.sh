#!/bin/sh
# Grammar and continuation tests, then optional background-worker tests.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-grammar-live-v15.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
case ${3:-grammar} in
grammar)
cat > "$w/probes" <<'PROBES'
probe if-true
command IF TRUE THEN ECHO YES ELSE ECHO NO FI
line ^YES$
end
probe if-false
command IF FALSE THEN ECHO NO ELSE ECHO YES FI
line ^YES$
end
probe for
command FOR I IN A B DO ECHO LOOP:$I DONE
line ^LOOP:A$
line ^LOOP:B$
end
probe while
command SET I A; WHILE TEST $I = A DO ECHO WHILE-OK; SET I B DONE
line ^WHILE-OK$
end
probe until
command SET I A; UNTIL TEST $I = B DO ECHO UNTIL-OK; SET I B DONE
line ^UNTIL-OK$
end
probe andor
command FALSE OR ECHO OR-OK; TRUE AND ECHO AND-OK
line ^OR-OK$
line ^AND-OK$
end
probe not
command NOT FALSE; ECHO STATUS:$?
line ^STATUS:0$
end
probe case
command CASE A IN WHEN B DO ECHO NO WHEN A DO ECHO CASE-OK ESAC
line ^CASE-OK$
end
probe group
command BEGIN ECHO GROUP-OK END
line ^GROUP-OK$
end
probe parens
command ( ECHO PAREN-OK )
line ^PAREN-OK$
end
probe def
command DEF F DO ECHO FUNC:$1 DONE; F ARG
line ^FUNC:ARG$
end
probe quoted-keyword
command ECHO 'IF' 'DONE' 'END'
line ^IF DONE END$
end
probe non-keyword
command ECHO IFX FORX BEGINX
line ^IFX FORX BEGINX$
end
probe substitution
command ECHO BEFORE $(ECHO SUB-OK) AFTER
line ^BEFORE SUB-OK AFTER$
end
probe multi-start
command ECHO 'IF TRUE THEN' > /CONFIG/GRAMV15
end
probe multi-blank
command ECHO '' >> /CONFIG/GRAMV15
end
probe multi-body
command ECHO 'ECHO MULTI-OK' >> /CONFIG/GRAMV15
end
probe multi-end
command ECHO 'FI' >> /CONFIG/GRAMV15
end
probe multi-source
command SOURCE /CONFIG/GRAMV15
line ^MULTI-OK$
end
probe multi-clean
command RM /CONFIG/GRAMV15
end
PROBES
;;
background)
cat > "$w/probes" <<'PROBES'
probe group-state
command SET BGVAR PARENT; BEGIN SET BGVAR CHILD; ECHO BG:$BGVAR END &; WAIT %1; ECHO PARENT:$BGVAR
line ^BG:CHILD$
line ^PARENT:PARENT$
end
probe group-andor
command BEGIN FALSE OR ECHO BGOR; TRUE AND ECHO BGAND; FALSE END &; WAIT %1; ECHO STATUS:$?
line ^BGOR$
line ^BGAND$
line ^STATUS:1$
end
probe group-if
command BEGIN IF FALSE THEN ECHO NO ELSE ECHO BGIF FI END &; WAIT %1
line ^BGIF$
end
probe group-for
command BEGIN FOR I IN A B DO ECHO BGF:$I DONE END &; WAIT %1
line ^BGF:A$
line ^BGF:B$
end
probe group-substitution
command BEGIN ECHO BEFORE $(ECHO BGSUB) AFTER END &; WAIT %1
line ^BEFORE BGSUB AFTER$
end
PROBES
;;
*) exit 2;;
esac
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
