#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-scope-cleanup-host-v210.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$base/../experiments/daimos-dsh-executor-scope-cleanup-20261208-v156.c" "$w/inner-wait-v210.h" <<'PY'
from pathlib import Path
import sys
def extract(path):
 s=Path(path).read_text();a=s.index('static int\ndsh_wait_inner_pipeline(const int *pids,unsigned int count,int cancel)\n{');b=s.index('\n}',a)+2;return s[a:b]
s=extract(sys.argv[1]);assert s==extract(sys.argv[2]);Path(sys.argv[3]).write_text(s)
source=Path(sys.argv[1]).read_text()
header=Path(sys.argv[1]).with_name('dsh.h').read_text()
out=source[source.index('#define DSH_JOB_STATUS_MASK'):source.index('/* Short requests')]
out+=header[header.index('struct dsh_job_progress {'):header.index('struct dsh_job {')]
for n in ('status','state','set_state','set_status'):
 start=source.index('dsh_job_'+n+'(')
 a=source.rindex('static ',0,start)
 b=source.index('\n}',start)+2
 out+=source[a:b]+'\n'
a=source.index('static int\ndsh_wait_events_v210(')
b=source.index('\n}',a)+2
out+=source[a:b]+'\n'
Path(sys.argv[3]).with_name('wait-events-v210.h').write_text(out)

PY
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$w" "$base/daimos-dsh-scope-cleanup-20261209-v210.c" -o "$w/test"
"$w/test"
