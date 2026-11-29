#!/bin/sh
set -eu
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
: "${KCC_PHASE_BUILD:?set directory containing cand-cpp/parse/gen/opt}"
: "${PDP10_TESTKIT:=$HOME/git/pdp10-testkit}"
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/kcc-stmtfacts-vla-v64i.XXXXXX")
echo "Evidence: $w"
cp "$src/vla-v64i.c" "$w/vla.c"
d="$KCC_PHASE_BUILD"
s="$PDP10_TESTKIT/support"
for mode in O n; do
    "$d/cand-cpp" -Pgnu99 "-$mode" -x=pdp6 -m=gas "$w/vla.c" > "$w/vla-$mode.kpt" 2>"$w/vla-$mode-cpp.log"
    "$d/cand-parse" -Pgnu99 "-$mode" -x=pdp6 -m=gas -S "$w/vla-$mode.kpt" -o "$w/vla-$mode.kir" >"$w/vla-$mode-parse.log" 2>&1
    flag=; test "$mode" != n || flag=-n
    "$d/cand-gen" $flag "$w/vla-$mode.kir" "-R=$w/vla-$mode.kp" >"$w/vla-$mode-gen.log" 2>&1
    "$d/cand-opt" "$w/vla-$mode.kp" "-R=$w/vla-$mode.s" >"$w/vla-$mode-opt.log" 2>&1
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step --step-limit 3000000 --timeout 35 --workdir "$w/vla-$mode" --name vla-v64i --expect __test_exit=0 "$s/crt0-upstream-v1.s" "$w/vla-$mode.s" "$s/exit-v1.s" "$s/abort-v1.s" >"$w/vla-$mode.log" 2>&1
    cat "$w/vla-$mode.log"
done
