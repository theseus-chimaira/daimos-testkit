#!/bin/sh
# Compiler regression: the incoming pointer must survive an indexed store.
set -eu
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/kcc-index-store-v173.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
kcc=${KCC_TEST_COMPILER:-$PDP10_PREFIX/bin/kcc}
echo "KCC index store evidence: $w"
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
fail=0
for mode in gen all; do
 (cd "$w"; TERM=dumb "$kcc" -S -v=nostats -Pgnu99 -O="$mode" -x=pdp6 -m=gas -R="index-$mode" "$base/daimos-kcc-index-store-20261208-v173.c")
 for emu in simh aap; do
  if p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 100000 --timeout 20 --workdir "$w/$mode-$emu" --name "index-v173-$mode-$emu" --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/exit.s" "$w/index-$mode.s" > "$w/$mode-$emu.log" 2>&1; then
   echo "$mode $emu: PASS"
  else
   echo "$mode $emu: FAIL"; tail -4 "$w/$mode-$emu.log"; fail=1
  fi
 done
done
exit "$fail"
