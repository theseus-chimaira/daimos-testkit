#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
base=$here/../../target/daimos-file-pdp6-v1
w=$(mktemp -d "$TMPDIR/file-cursor-test-v145.XXXXXX")
echo "Evidence: $w"
k=$DAIMOS_REPO/system/kernel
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
sed 's/daimos_file_pdp6_test(void)/file_baseline(void)/; /kword_t daimos_file_pdp6_result;/d' "$base/test.c" > "$w/base.c"
for c in gcc kcc; do
 if [ "$c" = gcc ]; then cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc; flags='-std=c99 -Os -march=pdp6 -mcpu=pdp6'; else cc=$PDP10_PREFIX/bin/kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
 for part in base test; do
  src=$w/base.c; [ "$part" != test ] || src=$here/test.c
  "$cc" $flags -I"$PDP10_PREFIX/include" -I"$base" -I"$k/fs" -I"$k/storage" -I"$k/core" -I"$k/mm" -S "$src" -o "$w/$c-$part.s"
 done
 for e in simh aap; do
  "$PDP10_PREFIX/bin/p10run" --machine pdp6 --emulator "$e" --mode deposit --exec-mode step --step-limit 1500000 --timeout 40 --workdir "$w/$c-$e" --name file-cursor-v145 --expect daimos_file_pdp6_result=0 "$base/start.s" "$w/$c-base.s" "$w/$c-test.s" "$w/stubs.s" "$k/fs/file_runtime.s" "$k/core/ret.s" > "$w/$c-$e.log" 2>&1 || { tail -30 "$w/$c-$e.log"; exit 1; }
  echo "$c $e integrated FILE baseline + cursor29 PASS"
 done
done
