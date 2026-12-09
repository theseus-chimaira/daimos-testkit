#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-group-controlpipe-v149.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
for v in regular compact; do
 src=$DAIMOS_REPO/userland/dsh/dsh_exec.c
 [ "$v" != compact ] || src=$base/../experiments/daimos-dsh-executor-controlpipe-20261208-v149.c
 python3 - "$src" "$v" "$w/receive-v149.h" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
regular=sys.argv[2]=='regular'; name='dsh_group_transfer' if regular else 'ir59_transfer'
def extract(signature):
 a=s.index(signature);b=s.index('\n}',a)+2;return s[a:b]+'\n'
out=extract('static int\n'+name+'(')+extract('int\ndsh_ir_worker_v62(')
out=out.replace('dsh_group_run_records(', 'run_records(').replace('ir60_run_records(', 'run_records(').replace(name+'(','transfer(')
Path(sys.argv[3]).write_text(out)
PY
 printf '%s: ' "$v"
 "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$w" "$base/daimos-dsh-group-controlpipe-20261208-v149.c" -o "$w/$v"
 "$w/$v"
done
