#!/bin/sh
set -eu
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
: "${KCC_SOURCE:=$HOME/git/kcc}"
: "${PDP10_TESTKIT:=$HOME/git/pdp10-testkit}"
: "${KCC_HOST:?set hosted compiler}"
: "${KCC_NATIVE_BUILD:?set native build directory}"
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/kcc-parse-node-test-v63y.XXXXXX")
echo "Evidence: $w"
cp "$src/fixture-node-v63y.c" "$w/node.c"
cd "$KCC_SOURCE"
"$KCC_HOST" -Pgnu99 -O -x=pdp6 -m=gas -DHOST_DAIMOS=1 -DHOST_UNIX=0 \
    -DKCC_PHASE_PARSE=1 -I. -Iself/include/ -Hself/include/ \
    -S "$w/node.c" -o "$w/node.s" >"$w/build.log" 2>&1
s="$PDP10_TESTKIT/support"
"$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
    --step-limit 3000000 --timeout 35 --workdir "$w/guest" \
    --name node-v63y --expect __test_exit=0 "$s/crt0-upstream-v1.s" \
    "$w/node.s" "$KCC_NATIVE_BUILD/ccnode-parse.s" \
    "$s/exit-v1.s" "$s/abort-v1.s" >"$w/guest.log" 2>&1 || { cat "$w/guest.log"; exit 1; }
cat "$w/guest.log"
: "${DAIMOS_SOURCE:=$HOME/git/DAIMOS}"
cp "$src/fixture-chain-v63y.c" "$w/chain.c"
set -- "-I$DAIMOS_SOURCE/userland/libc"
for sub in boot core drivers fs mm modules proc storage; do
    set -- "$@" "-I$DAIMOS_SOURCE/system/kernel/$sub"
done
"$KCC_HOST" -Pgnu99 -O -x=pdp6 -m=gas -DHOST_DAIMOS=1 -DHOST_UNIX=0 \
    -Iself/include/ -Hself/include/ "$@" "-I$PDP10_PREFIX/include" \
    -S "$w/chain.c" -o "$w/chain.s" >"$w/chain-build.log" 2>&1
for rt in daimos-chain daimos-chain-parse-v63y; do
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit --exec-mode step \
        --step-limit 3000000 --timeout 35 --workdir "$w/$rt" \
        --name chain-v63y --expect __test_exit=0 "$s/crt0-upstream-v1.s" \
        "$w/chain.s" "$KCC_NATIVE_BUILD/runtime/$rt.s" \
        "$s/exit-v1.s" "$s/abort-v1.s" >"$w/$rt.log" 2>&1 || { cat "$w/$rt.log"; exit 1; }
    cat "$w/$rt.log"
done
