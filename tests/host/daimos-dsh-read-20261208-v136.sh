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
python3 - "$lib/dsh_exec.c" "$base/../experiments/daimos-dsh-executor-read-20261208-v136.c" "$w/read-helper-v136.h" <<'PY'
from pathlib import Path
import sys
def helper(p):
 s=Path(p).read_text();a=s.index('/* READ consumes one bounded record');b=s.index('\nstatic int\ndsh_builtin',a);return s[a:b]
h=helper(sys.argv[1]);assert h==helper(sys.argv[2]);Path(sys.argv[3]).write_text(h)
PY
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections -DU_LIBC_PACKED_ONLY $incs "$base/daimos-dsh-read-20261208-v136.c" "$s6_test_source" "$DAIMOS_REPO/userland/libc/text.c" -o "$w/test"
"$w/test"
