#!/bin/sh
# Validate real DAIMOS static links against the compiler's multilib choice.
# Build in separate trees: changing GCCFLAGS alone is not a rebuild policy.
set -eu
: "${DAIMOS_REPO:?set DAIMOS_REPO}"
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-gcc-static-libgcc-v102.XXXXXXXX")
echo "Evidence: $work"
export PATH="$PDP10_PREFIX/bin:$PATH"
gcc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
export V102_REAL_DLINK="$PDP10_PREFIX/bin/dlink"
cat > "$work/link-v102" <<'LINK'
#!/bin/sh
set -eu
for arg in "$@"; do
    case "$arg" in */libgcc.a) printf '%s\n' "$arg" >> "$V102_LINK_TRACE";; esac
done
exec "$V102_REAL_DLINK" "$@"
LINK
chmod +x "$work/link-v102"
# Verify make's actual archive argument, not only the compiler query.
# The raw72 ABI is checked by the toolchain tests, not a DAIMOS boot.
for arch in pdp6 base; do
    flags="-std=gnu99 -Os -march=$arch -mtune=pdp6"
    expected=$("$gcc" $flags -print-libgcc-file-name)
    test -f "$expected"
    case "$arch:$expected" in
        pdp6:*/pdp6/libgcc.a) ;;
        base:*/pdp10-dec-none/3.2/libgcc.a) ;;
        *) echo "unexpected $arch archive: $expected" >&2; exit 1;;
    esac
    for part in userland kcore; do
        export V102_LINK_TRACE="$work/$part-$arch-v102.trace"
        root="$work/$part-$arch-v102"
        log="$work/$part-$arch-v102.log"
        if [ "$part" = userland ]; then
            image="$root/userland/init.dxr"
            make -C "$DAIMOS_REPO/userland" -j"${JOBS:-4}" \
                COMPILER=gcc PDP10_GCC="$gcc" GCCFLAGS="$flags" \
                PDP10_PREFIX="$PDP10_PREFIX" BUILD_ROOT="$root" \
                DLINK="$work/link-v102" "$image" > "$log" 2>&1 || {
                    tail -30 "$log" >&2; exit 1;
                }
        else
            image="$root/kcore.dxr"
            make -C "$DAIMOS_REPO/system/boot/pdp6" -j"${JOBS:-4}" \
                DAIMOS_MACHINE=pdp6 COMPILER=gcc PDP10_GCC="$gcc" \
                GCCFLAGS="$flags" PDP10_PREFIX="$PDP10_PREFIX" \
                BUILD="$root" BUILD_ROOT="$root-build" \
                DLINK="$work/link-v102" "$image" > "$log" 2>&1 || {
                    tail -30 "$log" >&2; exit 1;
                }
        fi
        test -s "$image"
        test "$(cat "$V102_LINK_TRACE")" = "$expected"
        echo "PASS $part $arch: $expected"
    done
done
