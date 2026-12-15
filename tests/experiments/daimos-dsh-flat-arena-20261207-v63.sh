#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
ast_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/retired-daimos/userland/dsh" && pwd)/dsh_parse.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-flat-arena-tests-v63.XXXXXX")
echo "Flat arena evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$base -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
python3 "$base/daimos-dsh-ir-parser-build-20261207-v57.py" "$DAIMOS_REPO" "$w/parser-v57.c"
python3 "$base/daimos-dsh-postfix-parser-20261207-v62.py" "$w/parser-v57.c" "$w/parser-v62.c"
python3 "$base/daimos-dsh-flat-arena-20261207-v63.py" "$DAIMOS_REPO" "$w" "$w"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-flat-arena-test-20261207-v63.c" "$w/parser-v63.c" "$w/lexer-v63.c" "$base/daimos-dsh-postfix-lower-20261207-v62.c" "$base/daimos-dsh-postfix-20261207-v62.c" "$s6_test_source" "$DAIMOS_REPO/userland/dsh/dsh_lex.c" "$ast_test_source" -o "$w/host"
"$w/host"
for src in dsh_s6 dsh_lex dsh_parse; do
    source="$DAIMOS_REPO/userland/dsh/$src.c"
    if [ "$src" = dsh_parse ]; then source="$ast_test_source"; fi
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_S6 $incs -S "$source" -o "$w/$src.s"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-flat-arena-test-20261207-v63.c" -o "$w/test.s"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-postfix-20261207-v62.c" -o "$w/wire.s"
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-postfix-lower-20261207-v62.c" -o "$w/lower.s"
for version in 62 63; do
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$w/parser-v$version.c" -o "$w/parser-v$version.s"
    das -F -C -L "$w/parser-v$version.labels" -O "$w/parser-v$version.dobj" "$w/parser-v$version.s"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$w/lexer-v63.c" -o "$w/lexer-v63.s"
das -F -C -O "$w/lexer-v63.dobj" "$w/lexer-v63.s"
das -F -C -L "$w/wire.labels" -O "$w/wire.dobj" "$w/wire.s"
das -F -C -L "$w/parser-v54.labels" -O "$w/parser-v54.dobj" "$w/dsh_parse.s"
for emu in simh aap; do
    mode=step
    [ "$emu" != simh ] || mode=go
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 12000000 --timeout 120 --workdir "$w/$emu" --name dsh_flat_arena_v63 --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$w/test.s" "$w/wire.s" "$w/lower.s" "$w/parser-v63.s" "$w/lexer-v63.s" "$w/dsh_s6.s" "$w/dsh_lex.s" "$w/dsh_parse.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" > "$w/$emu.log" 2>&1 || { tail -45 "$w/$emu.log"; exit 1; }
    echo "Flat arena GCC $emu: PASS"
done
