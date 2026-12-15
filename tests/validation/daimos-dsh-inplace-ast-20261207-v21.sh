#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
ast_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/retired-daimos/userland/dsh" && pwd)/dsh_parse.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-inplace-ast-test-v21.XXXXXX")
echo "In-place AST evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror $incs "$base/daimos-dsh-inplace-ast-20261207-v21.c" "$s6_test_source" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$ast_test_source" -o "$w/host"
"$w/host"
echo 'In-place AST host: PASS'
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-inplace-ast-20261207-v21.c" -o "$w/probe.s"
for src in dsh_s6 dsh_lex dsh_parse; do
    source="$DAIMOS_REPO/userland/dsh/$src.c"
    if [ "$src" = dsh_parse ]; then source="$ast_test_source"; fi
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_S6 $incs -S "$source" -o "$w/$src.s"
done
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 12000000 --timeout 120 --workdir "$w/$emu" --name dsh_inplace_ast_v21 --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/exit.s" "$w/probe.s" "$w/dsh_s6.s" "$w/dsh_lex.s" "$w/dsh_parse.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" > "$w/$emu.log" 2>&1 || { tail -45 "$w/$emu.log"; exit 1; }
    echo "In-place AST GCC $emu: PASS"
done
