#!/bin/sh
# Verify GCC ABI and fail-stop behavior with a test-owned recording sink.
# This is not the DAIMOS guest syscall acceptance test.
set -eu
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
PDP10_TESTKIT_REPO=${PDP10_TESTKIT_REPO:-"$DAIMOS_REPO/../pdp10-testkit"}
P10RUN="$PDP10_PREFIX/bin/p10run"
PDP10_GCC="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
: "${TMPDIR:=$HOME/tmp}"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-gcc-p10stdio-console-abi.XXXXXXXX")
if [ "${P10_STDIO_KEEP_WORK:-0}" != 1 ]; then
    trap 'rm -rf "$work"' EXIT HUP INT TERM
else
    echo "recording-sink evidence: $work"
fi
# Default remains the real installed runtime. An explicit candidate directory
# qualifies a source-built runtime without publishing it into the prefix.
if [ -n "${P10_STDIO_LIBDIR:-}" ] && [ -z "${P10_STDIO_INCLUDEDIR:-}" ]; then
    echo "Select matching candidate archives and headers together." >&2
    exit 2
fi
if [ -n "${P10_STDIO_INCLUDEDIR:-}" ] && [ -z "${P10_STDIO_LIBDIR:-}" ]; then
    echo "Select matching candidate archives and headers together." >&2
    exit 2
fi
libdir=${P10_STDIO_LIBDIR:-"$PDP10_PREFIX/lib/gcc-lib/pdp10-dec-none/3.2/freestanding"}
incdir=${P10_STDIO_INCLUDEDIR:-"$PDP10_PREFIX/pdp10-dec-none/include"}
test -f "$incdir/p10stdio-daimos.h" || {
    echo "missing canonical GCC console ABI header: $incdir/p10stdio-daimos.h" >&2
    exit 2
}
printf 'Runtime: %s\nHeaders: %s\n' "$libdir" "$incdir"
for name in p10stdio-format-integer.s p10stdio-daimos-console.s; do
    test -f "$libdir/$name" || {
        echo "missing selected GCC console ABI source: $name" >&2
        exit 2
    }
done
for name in libp10stdio-integer.a libp10stdio-daimos.a; do
    test -s "$libdir/$name" || {
        echo "missing selected GCC console archive: $name" >&2
        exit 2
    }
done

# Require actual DARC extraction and real cross-archive linking. The
# test-owned dsys_writechar sink records calls; this check explicitly
# does NOT exercise DAIMOS's monitor.
libgcc=$("$PDP10_GCC" -march=pdp6 -print-libgcc-file-name)
"$PDP10_GCC" -std=c89 -ffreestanding -fno-builtin -march=pdp6 \
    -O0 -I "$incdir" \
    -S "$base/daimos-gcc-stdio-console-abi.c" \
    -o "$work/console-client.s"
"$PDP10_PREFIX/bin/das" -F -C -O "$work/console-client.dobj" \
    "$work/console-client.s"
"$PDP10_PREFIX/bin/das" -F -C -O "$work/crt0.dobj" \
    "$PDP10_TESTKIT_REPO/support/crt0-upstream-v1.s"
"$PDP10_PREFIX/bin/dlink" -b 01000 \
    -M "$work/console-archive.map" \
    -o "$work/console-archive.dxr" \
    "$work/crt0.dobj" "$work/console-client.dobj" \
    "$libdir/libp10stdio-daimos.a" "$libdir/libp10stdio-integer.a" \
    "$libgcc"
for symbol in printf vprintf putchar puts sprintf dsys_writechar \
              __p10stdio_vformat; do
    grep -q "^$symbol[[:space:]]" "$work/console-archive.map" || {
        echo "real console archive linkage missing: $symbol" >&2
        exit 1
    }
done
echo "PASS: GCC console selected archive linkage"

for machine in pdp6 ka10 ki10 ks10; do
    for profile in O0 O2; do
        echo "CHECK GCC console ABI $machine $profile"
        "$P10RUN" --machine "$machine" --mode deposit --exec-mode step \
            --step-limit 100000000 --timeout 25 \
            --workdir "$work/run-$machine-$profile" \
            --name "gcc-console-abi-$machine-$profile" \
            --gcc-extra "-$profile" \
            --gcc-extra "-I$incdir" \
            --expect __test_exit=0 --expect fail_id=0 \
            "$PDP10_TESTKIT_REPO/support/crt0-upstream-v1.s" \
            "$base/daimos-gcc-stdio-console-abi.c" \
            "$libdir/p10stdio-daimos-console.s" \
            "$libdir/p10stdio-format-integer.s"
    done
done
echo "PASS GCC console stdarg/output error ABI: eight simulated CPUs/modes"
