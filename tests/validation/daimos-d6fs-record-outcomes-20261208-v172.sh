#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
w=$(mktemp -d "$TMPDIR/d6fs-record-outcomes-v172.XXXXXX")
echo "Record outcomes evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
{ printf '.text\n.globl d6fs_provider_write_words\n'; sed -n '/^d6fs_provider_write_words:/,/^; int d6fs_provider_readdir/p' "$DAIMOS_REPO/system/kernel/fs/d6fs_runtime.s"; printf '\nkret_neg1: seto 1,\n popj 17,\n.bss\n.globl __test_exit\n__test_exit: .block 1\n'; } > "$w/provider.s"
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-d6fs-record-outcomes-20261208-v172.c" -o "$w/gcc.s"
(cd "$w"; TERM=dumb kcc -S -v=nostats -Pgnu99 -O -x=pdp6 -m=gas $incs -R=kcc "$base/daimos-d6fs-record-outcomes-20261208-v172.c")
for compiler in gcc kcc; do
 for emu in simh aap; do
  p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 1500000 --timeout 60 --workdir "$w/$compiler-$emu" --name "record-v172-$compiler-$emu" --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/provider.s" "$w/$compiler.s" > "$w/$compiler-$emu.log" 2>&1 || { tail -45 "$w/$compiler-$emu.log"; exit 1; }
  echo "Record outcomes $compiler $emu: 12/12 PASS"
 done
done
