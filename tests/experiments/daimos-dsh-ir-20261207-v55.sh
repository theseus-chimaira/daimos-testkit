#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-ir-tests-v55.XXXXXX")
echo "IR experiment evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-ir-test-20261207-v55.c" "$base/daimos-dsh-ir-20261207-v55.c" "$DAIMOS_REPO/userland/dsh/dsh_s6.c" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$DAIMOS_REPO/userland/dsh/dsh_parse.c" -o "$w/host"
"$w/host"
for src in dsh_s6 dsh_lex dsh_parse; do
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_S6 $incs -S "$DAIMOS_REPO/userland/dsh/$src.c" -o "$w/$src.s"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-ir-20261207-v55.c" -o "$w/ir.s"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-ir-test-20261207-v55.c" -o "$w/test.s"
das -F -C -L "$w/ir.labels" -O "$w/ir.dobj" "$w/ir.s"
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 12000000 --timeout 120 --workdir "$w/$emu" --name dsh_ir_v55 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/test.s" "$w/ir.s" "$w/dsh_s6.s" "$w/dsh_lex.s" "$w/dsh_parse.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$emu.log" 2>&1 || { tail -45 "$w/$emu.log"; exit 1; }
    echo "IR GCC $emu: PASS"
done
