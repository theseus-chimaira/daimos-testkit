#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
base=$here/../../target/daimos-file-pdp6-v1
w=$(mktemp -d "$TMPDIR/file-cursor-test-v142.XXXXXX")
echo "Evidence: $w"
k=$DAIMOS_REPO/system/kernel
python3 "$here/build.py" "$DAIMOS_REPO" "$w"
# Existing old FILE fixture needs two newer provider guards. Preserve its
# actual component/dup/lock/word-I/O assertions in the new native test.
python3 - "$base/stubs.s" "$w/stubs.s" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
s=s.replace('vfs_readchar:\n','').replace('vfs_writechar:\n','').replace('vfs_stat:\n','')
s=s.replace('vfs_sync:\n        setz    1,','vfs_sync:\n        skipn   file_test_sync_fail\n        jrst    kret_zero\n        seto    1,')
s+='''
.text
.globl vfs_dtfs_poisoned_slot_v1531
.globl vfs_dtfs_owner_admit_v1562
vfs_dtfs_poisoned_slot_v1531:
 jrst kret_neg1
vfs_dtfs_owner_admit_v1562:
 jrst kret_zero
vfs_readchar:
 movei 4,0102
 movem 4,(3)
 movei 1,1
 popj 17,
vfs_writechar:
 jrst kret_zero
vfs_stat:
 skipn file_test_stat_fail
 jrst stat_success
 jrst kret_neg1
stat_success:
 movei 4,0400
 movem 4,3(2)
 jrst kret_zero
.data
.globl proc_high_slot
proc_high_slot: .word 0
'''
Path(sys.argv[2]).write_text(s)
PY
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
sed 's/daimos_file_pdp6_test(void)/file_baseline(void)/; /kword_t daimos_file_pdp6_result;/d' "$base/test.c" > "$w/base.c"
# The copied fixture's relative include resolves via original directory.
for part in base test; do
 src=$w/base.c; [ "$part" != test ] || src=$here/test.c
 "$cc" -std=c99 -Os -march=pdp6 -mcpu=pdp6 -I"$base" -I"$k/fs" -I"$k/storage" -I"$k/core" -I"$k/mm" -S "$src" -o "$w/$part.s"
done
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode go --timeout 15 --workdir "$w/run" --name file-cursor-v142 --expect daimos_file_pdp6_result=0 "$base/start.s" "$w/base.s" "$w/test.s" "$w/stubs.s" "$w/file_runtime.s" "$k/core/ret.s" > "$w/run.log" 2>&1 || { tail -30 "$w/run.log"; exit 1; }
cat "$w/run.log"
