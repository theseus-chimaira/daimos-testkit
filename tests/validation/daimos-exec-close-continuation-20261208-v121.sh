#!/bin/sh
# Link the real dispatcher and close loop with controlled provider boundaries.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/exec-close-continuation-v121.XXXXXX")
echo "EXEC continuation evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
{
    printf '.text\n.globl native_sys_exec\n'
    sed -n '/^native_sys_exec:$/,/^; Read one raw 128-word DECtape block/p' "$DAIMOS_REPO/system/kernel/proc/syscall_dispatch_pdp6.s" | sed '$d'
    sed -n '/^        \.globl  file_close_mask_v117$/,/^; int file_close_all/p' "$DAIMOS_REPO/system/kernel/fs/file_runtime.s" | sed '$d'
} > "$w/leaf.s"
python3 - "$w" <<'PY'
import sys
from pathlib import Path
w=Path(sys.argv[1]); s=(w/'leaf.s').read_text()
a=s.index('        move    6,file_table',s.index('native_sys_exec_commit:'))
b=s.index('        move    1,2',a)
c=s.index('        pop     17,5',b)
d=s.index('native_sys_exec_enter_v117:',c)
(w/'unsafe.s').write_text(s[:a]+s[b:c].replace('native_sys_exec_close_fail_v120','native_sys_exec_fatal_v117')+'        jrst    native_sys_exec_enter_v117\n'+s[d:])
PY
for v in leaf unsafe; do
    case $v in leaf) expected=0;; unsafe) expected=3;; esac
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step --start 1000 --step-limit 100000 --timeout 20 --workdir "$w/$v" --name "exec-close-$v-v121" --expect "__test_exit=$expected" "$base/daimos-test-crt0-v1.s" "$w/$v.s" "$base/daimos-exec-close-continuation-20261208-v121.s" > "$w/$v.log" 2>&1 || { tail -30 "$w/$v.log"; exit 1; }
done
echo 'EXEC close continuation: V1/V2, precommit error, postcommit refusal, sleep clobber and unsafe mutant PASS'
