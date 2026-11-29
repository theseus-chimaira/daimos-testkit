#!/bin/sh
# Exercise both actual native runtime variants with mocked DAIMOS syscalls.
set -eu
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
: "${KCC_SOURCE:=$HOME/git/kcc}"
: "${DAIMOS_SOURCE:=$HOME/git/DAIMOS}"
: "${PDP10_TESTKIT:=$HOME/git/pdp10-testkit}"
: "${KCC_NATIVE_BUILD:?set KCC_NATIVE_BUILD to native build directory}"
: "${KCC_HOST:?set KCC_HOST to hosted kcc executable}"
src=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/kcc-backend-runtime-test-v64v.XXXXXX")
echo "Evidence: $w"
cp "$src/fixture-v64v.c" "$w/fixture.c"
cd "$KCC_SOURCE"
set -- "-I$DAIMOS_SOURCE/userland/libc"
for sub in boot core drivers fs mm modules proc storage; do
    set -- "$@" "-I$DAIMOS_SOURCE/system/kernel/$sub"
done
"$KCC_HOST" -Pgnu99 -O -x=pdp6 -m=gas -DHOST_DAIMOS=1 -DHOST_UNIX=0 \
    -Iself/include/ -Hself/include/ "$@" "-I$PDP10_PREFIX/include" \
    -S "$w/fixture.c" -o "$w/fixture.s" >"$w/fixture-build.log" 2>&1
s="$PDP10_TESTKIT/support"
for rt in daimos-bootstrap daimos-bootstrap-backend-v64v; do
    mkdir "$w/$rt"
    asm="$w/fixture.s"
    if [ "$rt" = daimos-bootstrap-backend-v64v ]; then
        asm="$w/backend.s"
        "$KCC_HOST" -Pgnu99 -O -x=pdp6 -m=gas -DHOST_DAIMOS=1 -DHOST_UNIX=0 \
            -DKCC_TEST_BACKEND_V64V=1 -Iself/include/ -Hself/include/ "$@" \
            "-I$PDP10_PREFIX/include" -S "$w/fixture.c" -o "$asm" \
            >"$w/backend-build.log" 2>&1
    fi
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode step --step-limit 3000000 --timeout 35 \
        --workdir "$w/$rt" --name runtime-v64v --expect __test_exit=0 \
        "$s/crt0-upstream-v1.s" "$asm" \
        "$KCC_NATIVE_BUILD/runtime/$rt.s" "$s/exit-v1.s" "$s/abort-v1.s" \
        >"$w/$rt.log" 2>&1 || { cat "$w/$rt.log"; exit 1; }
    cat "$w/$rt.log"
done
