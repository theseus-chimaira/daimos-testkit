#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-scope-cleanup-host-v156.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$base/../experiments/daimos-dsh-executor-scope-cleanup-20261208-v156.c" "$w/inner-wait-v156.h" <<'PY'
from pathlib import Path
import sys
def extract(path):
 s=Path(path).read_text();a=s.index('static int\ndsh_wait_inner_pipeline(const int *pids,unsigned int count,int cancel)\n{');b=s.index('\n}',a)+2;return s[a:b]
s=extract(sys.argv[1]);assert s==extract(sys.argv[2]);Path(sys.argv[3]).write_text(s)
PY
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$w" "$base/daimos-dsh-scope-cleanup-20261208-v156.c" -o "$w/test"
"$w/test"
