#!/bin/sh
# Exercise actual-length positional records through nested evaluation.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-compact-argv-live-v25.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cat > "$w/probes" <<'PROBES'
probe define-wide
command DEF F DO SHIFT; ECHO POS:$0:$1:$# DONE
end
probe max-argc
command F A B C D E F G H I J K L M N O P Q R S T U V W
line ^POS:F:B:22$
end
probe local-argc
command F A B C
line ^POS:F:B:2$
end
probe define-nested
command DEF G DO F A B C D E; ECHO OUT:$1:$# DONE
end
probe nested-wide
command G A B C D E F G H I J K L M N O P Q R S T U V W
line ^POS:F:B:4$
line ^OUT:A:23$
end
probe nested-repeat
command G FIRST LAST A B C; F A B C D E
line ^POS:F:B:4$
line ^OUT:FIRST:5$
end
probe redefine-wide
command DEF F DO ECHO $1; SHIFT; ECHO REST:$1:$# DONE
end
probe max-length
command F ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKL A B C D E
line ^ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKL$
line ^REST:A:5$
end
probe empty-argument
command F '' B C D E
line ^REST:B:4$
end
probe source-file
command ECHO 'SHIFT; ECHO SRC:$1:$#' > /CONFIG/ARGV25
end
probe source-wide
command SOURCE /CONFIG/ARGV25 A B C D E F G H I J K L M N O P Q R S T U V
line ^SRC:B:21$
end
probe source-nested
command DSH -C 'SOURCE /CONFIG/ARGV25 A B C D E; ECHO OUT:$1:$#' ONE TWO
line ^SRC:B:4$
line ^OUT:ONE:2$
end
probe source-inherit
command DSH -C 'SOURCE /CONFIG/ARGV25; ECHO OUT:$1:$#' ONE TWO THREE FOUR FIVE
line ^SRC:TWO:4$
line ^OUT:ONE:5$
end
probe source-clean
command RM /CONFIG/ARGV25
end
PROBES
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES="$w/probes"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$1" off "${2:-96}"
