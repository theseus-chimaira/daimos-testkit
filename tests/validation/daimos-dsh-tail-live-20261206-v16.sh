#!/bin/sh
# Escape handling and evaluator tail transitions with real DCS.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-tail-live-v16.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe escaped-keywords
command ECHO \IF \DONE \END \AND \OR \NOT
line ^IF DONE END AND OR NOT$
end
probe mixed-escaped-keyword
command ECHO I\F D\ONE E\ND
line ^IF DONE END$
end
probe group-literal-keywords
command BEGIN ECHO 'IF' 'DONE' 'END' 'AND' 'OR' END &; WAIT %1
line ^IF DONE END AND OR$
end
probe group-escaped-keywords
command BEGIN ECHO \IF \DONE \END \AND \OR END &; WAIT %1
line ^IF DONE END AND OR$
end
probe group-empty-quote-keywords
command BEGIN ECHO I''F D""ONE E''ND A''ND O''R END &; WAIT %1
line ^IF DONE END AND OR$
end
probe group-empty-quote-expansion
command EXPORT EQV=VALUE; BEGIN ECHO $''EQV A''B END &; WAIT %1
line ^VALUE AB$
end
probe list-status
command FALSE; ECHO STATUS:$?; TRUE; ECHO STATUS:$?
line ^STATUS:1$
line ^STATUS:0$
end
probe and-short
command FALSE AND ECHO BAD; ECHO STATUS:$?
line ^STATUS:1$
not_contains BAD
end
probe or-short
command TRUE OR ECHO BAD; ECHO STATUS:$?
line ^STATUS:0$
not_contains BAD
end
probe if-status
command IF FALSE THEN ECHO BAD ELSE ECHO STATUS:$? FI
line ^STATUS:1$
not_contains BAD
end
probe if-empty
command IF FALSE THEN ECHO BAD FI; ECHO STATUS:$?
line ^STATUS:0$
not_contains BAD
end
probe group-status
command BEGIN FALSE END; ECHO STATUS:$?
line ^STATUS:1$
end
probe case-status
command CASE A IN WHEN B DO ECHO BAD WHEN A DO FALSE ESAC; ECHO STATUS:$?
line ^STATUS:1$
not_contains BAD
end
probe case-no-match
command CASE A IN WHEN B DO FALSE ESAC; ECHO STATUS:$?
line ^STATUS:0$
end
probe nested-tail
command BEGIN IF TRUE THEN BEGIN ECHO NESTED END FI END
line ^NESTED$
end
probe for-status
command FOR I IN A B DO FALSE DONE; ECHO STATUS:$?
line ^STATUS:1$
end
probe return-define
command DEF F DO IF TRUE THEN BEGIN RETURN 7; ECHO BAD END FI DONE
end
probe return-tail
command F; ECHO STATUS:$?
line ^STATUS:7$
not_contains BAD
end
probe exit-tail
command DSH -C 'BEGIN IF TRUE THEN EXIT 7 FI END; ECHO BAD'; ECHO STATUS:$?
line ^STATUS:7$
not_contains BAD
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
