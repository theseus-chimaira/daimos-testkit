#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-lexer-test-v81.XXXXXX")
echo "Lexer differential evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$base -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
src="$base/daimos-dsh-lexer-test-20261207-v81.c"
flags="-std=c99 -O2 -Wall -Wextra -Werror -ffunction-sections -fdata-sections"
"${HOST_CC:-cc}" $flags $incs -Dpf63_lex=old_lex -c "$1" -o "$w/old.o"
"${HOST_CC:-cc}" $flags $incs -DHOST_TEST -Wl,--gc-sections "$src" "$2" "$s6_test_source" "$w/old.o" -o "$w/host"
"$w/host"
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -Dpf63_lex=old_lex -S "$1" -o "$w/$compiler-old.s"
    "$cc" $flags $incs -S "$2" -o "$w/$compiler-new.s"
    "$cc" $flags $incs -S "$src" -o "$w/$compiler-test.s"
    p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/$compiler" --name lexer_v81 --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$w/$compiler-"*.s "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" > "$w/$compiler.log" 2>&1 || { tail -30 "$w/$compiler.log"; exit 1; }
    echo "$compiler SIMH exact lexer PASS"
done
