#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
w=$(mktemp -d "$TMPDIR/proc-run-commit-v152.XXXXXX")
echo "Evidence: $w"
python3 "$here/patch.py" "$DAIMOS_REPO" "$w/candidate"
python3 - "$w" <<'PY'
from pathlib import Path
import sys
w=Path(sys.argv[1]);s=(w/'candidate/proc_run.s').read_text();s=s[s.index('proc_run_map_done:'):s.index('proc_run_startup_failed:')]
head='.text\n.globl proc_run_map_done\n.equ PROC_FILE_TABLE_OFFSET,026\n.equ PROC_SCHED_SRUN_LH,0200024\n'
(w/'actual.s').write_text(head+s)
a=s.index('        move    2,file_table');b=s.index('        movei   1,PROC_FILE_TABLE_OFFSET(014)');(w/'mutant.s').write_text(head+s[:a]+s[b:])
PY
for e in simh aap; do
 for v in actual mutant; do
  if "$PDP10_PREFIX/bin/p10run" --machine pdp6 --emulator "$e" --mode deposit --exec-mode step --step-limit 150000 --timeout 25 --workdir "$w/$e-$v" --name "run-commit-v152-$e-$v" --expect __test_exit=0 "$here/../../validation/daimos-test-crt0-v1.s" "$here/run-commit.s" "$w/$v.s" > "$w/$e-$v.log" 2>&1; then
   [ "$v" = actual ] || { echo 'mutant unexpectedly passed'; exit 1; }
  else
   [ "$v" = mutant ] && grep -q '^FAIL: __test_exit: got' "$w/$e-$v.log" || { tail -30 "$w/$e-$v.log"; exit 1; }
  fi
 done
 echo "$e: 5 publication cases and guard-removal mutant PASS"
done
