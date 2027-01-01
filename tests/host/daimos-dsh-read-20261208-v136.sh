#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-read-host-v136.XXXXXX")
echo "READ host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/dsh
incs="-I$w -I$lib -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
# Exercise the historical reference and the current production helper with
# the same semantic fixture. Source equality is not a behavioral contract.
for kind in reference current; do
    mkdir -p "$w/$kind"
    if [ "$kind" = reference ]; then
        source="$base/../experiments/daimos-dsh-executor-read-20261208-v136.c"
    else
        source="$lib/dsh_exec.c"
    fi
    python3 - "$source" "$w/$kind/read-helper-v136.h" <<'PYREAD'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
a=s.index('/* READ consumes one bounded record')
b=s.index('\nstatic int\ndsh_builtin',a)
helper=s[a:b]
if 'dsh_name_valid(' in helper:
    c=s.index('static int\ndsh_name_valid(')
    d=s.index('\n}\n',c)+2
    helper=s[c:d]+'\n\n'+helper
Path(sys.argv[2]).write_text(helper)
PYREAD
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections -DU_LIBC_PACKED_ONLY -I"$w/$kind" $incs "$base/daimos-dsh-read-20261208-v136.c" "$s6_test_source" "$base/../lib/host-s6.c" "$lib/dsh_s6_text.c" "$lib/dsh_env.c" "$DAIMOS_REPO/userland/libc/text.c" -o "$w/$kind/test"
    echo "$kind:"
    "$w/$kind/test"
done
