#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-nested-wait-v146.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$base/../experiments/daimos-dsh-executor-nested-20261208-v146.c" "$w/inner-wait-v146.h" <<'PY'
from pathlib import Path
import sys
def extract(path):
 s=Path(path).read_text();a=s.index('static int\ndsh_wait_inner_pipeline(');b=s.index('\nstatic int\ndsh_exec_pipeline(',a);return s[a:b]
s=extract(sys.argv[1]);assert s==extract(sys.argv[2]);Path(sys.argv[3]).write_text(s)
PY
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$w" "$base/daimos-dsh-nested-wait-20261208-v146.c" -o "$w/test"
"$w/test"
