#!/bin/sh
# Extend the V210 extraction fixture with the actual fresh/resumed callers.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${1:?baseline tree}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-job-host-v237.XXXXXX")
echo "V237 lifecycle evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
for variant in base candidate; do
 case "$variant" in base) repo=$1;; *) repo=$DAIMOS_REPO;; esac
 d=$repo/userland/dsh
 python3 - "$d" "$w" <<'PY'
from pathlib import Path
import sys
d,w=map(Path,sys.argv[1:])
s=(d/'dsh_exec.c').read_text()
t=s[s.index('#define DSH_JOB_STATUS_MASK'):s.index('/* Short requests')]
def fun(n):
 a=s.index('\n'+n+'(')
 b=s.index('\n}',a)+2
 return s[s.rindex('\nstatic ',0,a)+1:b]+'\n'
for n in ('dsh_tty_give','dsh_tty_take','dsh_tty_mode',
    'dsh_job_status','dsh_job_state','dsh_job_tty_mode','dsh_job_set_state',
    'dsh_job_set_status','dsh_job_set_tty','dsh_job_release','dsh_job_store',
    'dsh_wait_events_v210'):
 t+=fun(n)
for n in ('dsh_wait_progress_v237','dsh_wait_pause_v237'):
 if '\n'+n+'(' in s:t+=fun(n)
for n in ('dsh_wait_fresh_v210','dsh_job_poll_one','dsh_wait_job_slot'):
 t+=fun(n)
(w/'job-progress-v237.inc').write_text(t)
PY
 incs="-I$w -I$d -I$repo/userland/libc -I$PDP10_PREFIX/include"
 for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$repo/system/kernel/$dir"; done
 extra=
 if grep -Fq 'struct dsh_job jobs[DSH_MAX_JOBS]' "$d/dsh.h"; then extra=-DDSH_DIRECT_SLOTS_V237; fi
 "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -DDSH_MINIMAL_PROFILE=1 $extra $incs "$base/daimos-dsh-job-progress-20261209-v237.c" -o "$w/$variant"
 "$w/$variant" > "$w/$variant.txt"
done
cmp "$w/base.txt" "$w/candidate.txt"
tail -1 "$w/candidate.txt"
