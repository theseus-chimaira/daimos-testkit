#!/bin/sh
# Unified expansion: small and wide argv, alias growth, glob and capture.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-expand-live-v17.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe small
command ECHO A B C
line ^A B C$
end
probe five
command ECHO A B C D
line ^A B C D$
end
probe wide
command ECHO A B C D E F G H I J K L M N O P Q R S T U V W
line ^A B C D E F G H I J K L M N O P Q R S T U V W$
end
probe alias-small
command ALIAS ZZ='ECHO A B'; ZZ C
line ^A B C$
end
probe alias-grow
command ALIAS ZZ='ECHO A B C D'; ZZ E F
line ^A B C D E F$
end
probe alias-wide-grow
command ZZ E F G H I J K L M N O P Q R S T U V W
line ^A B C D E F G H I J K L M N O P Q R S T U V W$
end
probe alias-overflow
command ZZ E F G H I J K L M N O P Q R S T U V W X; ECHO STATUS:$?
line ^STATUS:2$
end
probe alias-quote-tail
command ALIAS ZZ='ECHO A B C D'; ZZ '*'
line ^A B C D \*$
end
probe alias-empty
command ALIAS ZZ=' '; ZZ; ECHO STATUS:$?
line ^STATUS:2$
end
probe alias-clean
command UNALIAS ZZ
end
probe glob-create-one
command ECHO ONE > /CONFIG/EXV17A
end
probe glob-create-two
command ECHO TWO > /CONFIG/EXV17B
end
probe glob-small
command ECHO /CONFIG/EXV17*
contains /CONFIG/EXV17A
contains /CONFIG/EXV17B
end
probe glob-wide
command ECHO A B C D /CONFIG/EXV17* Z
contains A B C D
contains /CONFIG/EXV17A
contains /CONFIG/EXV17B
contains Z
end
probe glob-variable
command SET P '/CONFIG/EXV17*'; ECHO $P
contains /CONFIG/EXV17A
contains /CONFIG/EXV17B
end
probe glob-quoted
command ECHO "$P"
line ^/CONFIG/EXV17\*$
end
probe glob-no-match
command ECHO /CONFIG/EXV17NOMATCH*
line ^/CONFIG/EXV17NOMATCH\*$
end
probe glob-alias
command ALIAS ZZ='ECHO /CONFIG/EXV17*'; ZZ LAST
contains /CONFIG/EXV17A
contains /CONFIG/EXV17B
contains LAST
end
probe glob-overflow
command ECHO A B C D E F G H I J K L M N O P Q R S T U V /CONFIG/EXV17*; ECHO STATUS:$?
line ^STATUS:2$
end
probe glob-cleanup
command UNALIAS ZZ; RM /CONFIG/EXV17A /CONFIG/EXV17B
end
probe capture
command ECHO BEFORE $(ECHO SUB) AFTER
line ^BEFORE SUB AFTER$
end
probe capture-wide
command ECHO A B C D $(ECHO SUB) E F
line ^A B C D SUB E F$
end
probe capture-alias
command ALIAS ZZ='ECHO A B C D'; ZZ $(ECHO SUB) LAST
line ^A B C D SUB LAST$
end
probe nested-define
command DEF F DO ECHO F:$1:$# DONE
end
probe nested-wide
command F A B C D E F G H I
line ^F:A:9$
end
probe nested-source-file
command ECHO 'SHIFT; ECHO SRC:$1:$#' > /CONFIG/EXV17S
end
probe nested-source
command DSH -C 'SOURCE /CONFIG/EXV17S A B C D E F; ECHO OUT:$1:$#' ONE TWO
line ^SRC:B:5$
line ^OUT:ONE:2$
end
probe nested-source-clean
command RM /CONFIG/EXV17S
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
