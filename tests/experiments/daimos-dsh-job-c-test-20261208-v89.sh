#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-job-c-test-v89.XXXXXX")
echo "Job C evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" "$base" <<'PY'
from pathlib import Path
import sys,re
w,base=map(Path,sys.argv[1:]);s=(base/'daimos-dsh-executor-20261208-v87.c').read_text();defs='\n'.join(l for l in s.splitlines() if l.startswith('#define DSH_JOB_'))+'\n'
def extract(v):
    s=(base/('daimos-dsh-executor-20261208-v%d.c'%v)).read_text()
    a=s.index('static int\ndsh_parse_uint(');b=s.index('static int\ndsh_builtin_source(',a)
    c=s.index('static unsigned int\ndsh_job_status(');d=s.index('static int\ndsh_wait_pgrp(',c)
    e=s.index('static int\ndsh_job_find(');f=s.index('static void\ndsh_job_poll_one(',e)
    return s[a:b]+s[c:d]+s[e:f]
old=re.sub(r'\bdsh_(job_\w+|parse_uint)\b',r'ref_\1',extract(87));new=extract(89)
(w/'job-bodies-v89.h').write_text(defs+old+new)
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$c" $flags $incs -S "$base/daimos-dsh-job-c-test-20261208-v89.c" -o "$w/$cc.s"
    p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/$cc-simh" --name job_c_v89 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$cc.s" "$DAIMOS_REPO/userland/libc/s6_uint-v1.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$cc.log" 2>&1 || { tail -30 "$w/$cc.log"; exit 1; }
    echo "$cc differential PASS"
done
