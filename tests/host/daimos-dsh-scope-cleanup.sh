#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-scope-cleanup.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
src=$DAIMOS_REPO/userland/dsh
# Retain the original extraction method, but test the current functions
# and use production structure definitions and syscall constants.
python3 - "$src/dsh_exec.c" "$w/wait-helpers.h" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
out=s[s.index('#define DSH_JOB_STATUS_MASK'):s.index('/* Short requests')]
out+=next(line for line in s.splitlines() if line.startswith('#define DSH_WAIT_INTERRUPTED '))+'\n'
def fun(name):
    if name=='dsh_wait_inner_pipeline':
        a=s.index('\n'+name+'(const int *pids,unsigned int count,int cancel)\n{')
    else:
        a=s.index('\n'+name+'(')
    b=s.index('\n}',a)+2
    return s[s.rindex('\nstatic ',0,a)+1:b]+'\n'
for n in ('dsh_job_status','dsh_job_state','dsh_job_set_state',
          'dsh_job_set_status','dsh_wait_inner_pipeline','dsh_wait_events'):
    out+=fun(n)
Path(sys.argv[2]).write_text(out)
PY
incs="-I$w -I$src -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for minimal in 0 1; do
    echo "Scope/WAIT minimal=$minimal"
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -DDSH_MINIMAL_PROFILE="$minimal" $incs "$base/daimos-dsh-scope-cleanup.c" -o "$w/test-$minimal"
    "$w/test-$minimal"
done
