#!/bin/sh
set -eu
TMPDIR=${TMPDIR:-$HOME/tmp}
PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
DAIMOS_TOOLS_REPO=${DAIMOS_TOOLS_REPO:-$HOME/git/daimos-tools}
export TMPDIR PDP10_PREFIX
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
work=$(mktemp -d "$TMPDIR/ovlhash.XXXXXX")
echo "Evidence: $work"
# The same reference vectors must work on LP64 and ILP32 host tools.
"${HOSTCC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"$DAIMOS_TOOLS_REPO" \
    "$here/test.c" "$DAIMOS_TOOLS_REPO/ovlhash.c" -o "$work/host"
"$work/host"
echo "PASS: host (11 SHA-256 identity vectors)"
for machine in pdp6 ka10; do
    for compiler in kcc gcc; do
        case "$compiler" in
            kcc) cc="$PDP10_PREFIX/bin/kcc"; flags="-Pgnu99 -O -x=$machine -m=gas";;
            gcc) cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"; flags="-std=gnu99 -Os -march=$machine -mcpu=$machine";;
        esac
        for source in test ovlhash; do
            case "$source" in
                test) src="$here/test.c";;
                *) src="$DAIMOS_TOOLS_REPO/ovlhash.c";;
            esac
            "$cc" $flags -DOVLPACK_NATIVE -I"$DAIMOS_TOOLS_REPO" -S "$src" -o "$work/$machine-$compiler-$source.s"
        done
        "$PDP10_PREFIX/bin/p10run" --machine "$machine" --mode deposit \
            --exec-mode go --start 1000 --timeout 120 \
            --workdir "$work/$machine-$compiler" --name ovlhash \
            --expect __test_exit=0 "$here/../daimos-test-crt0.s" \
            "$work/$machine-$compiler-test.s" "$work/$machine-$compiler-ovlhash.s" \
            > "$work/$machine-$compiler.log" 2>&1 || { cat "$work/$machine-$compiler.log"; exit 1; }
        echo "PASS: $machine $compiler (11 SHA-256 identity vectors)"
    done
done
