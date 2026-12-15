#!/bin/sh
# Reuse the previously qualified V237 differential trace as reference.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-job-progress.XXXXXX")
echo "Job lifecycle evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
d=$DAIMOS_REPO/userland/dsh
python3 - "$d" "$w" <<'PY'
from pathlib import Path
import sys
d,w=map(Path,sys.argv[1:])
s=(d/'dsh_exec.c').read_text()
t=s[s.index('#define DSH_JOB_STATUS_MASK'):s.index('/* Short requests')]
t+=next(l for l in s.splitlines() if l.startswith('#define DSH_WAIT_INTERRUPTED '))+'\n'
def fun(n):
    a=s.index('\n'+n+'(')
    b=s.index('\n}',a)+2
    return s[s.rindex('\nstatic ',0,a)+1:b]+'\n'
for n in ('dsh_tty_give','dsh_tty_take','dsh_tty_mode','dsh_job_status',
    'dsh_job_state','dsh_job_tty_mode','dsh_job_set_state','dsh_job_set_status',
    'dsh_job_set_tty','dsh_job_release','dsh_job_store','dsh_wait_events',
    'dsh_wait_fresh','dsh_job_poll_one','dsh_job_continue','dsh_wait_job_slot'):
    t+=fun(n)
(w/'job-progress.inc').write_text(t)
PY
incs="-I$w -I$d -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
for minimal in 0 1; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -DDSH_MINIMAL_PROFILE="$minimal" $incs "$base/daimos-dsh-job-progress.c" -o "$w/test-$minimal"
    "$w/test-$minimal" > "$w/trace-$minimal.txt"
    sed 's/ *$//' "$w/trace-$minimal.txt" > "$w/normalized-$minimal.txt"
    cmp "$base/daimos-dsh-job-progress-reference.txt" "$w/normalized-$minimal.txt"
    printf 'minimal=%s: ' "$minimal"
    tail -1 "$w/normalized-$minimal.txt"
done
