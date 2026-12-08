#!/bin/sh
# Validate the installed GCC default and stale-object invalidation on a
# real compiler switch. Explicit KCC remains an independent build path.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${TMPDIR:=$HOME/tmp}"
export PATH="$PDP10_PREFIX/bin:$PATH" TMPDIR
unset COMPILER CC
work=$(mktemp -d "$TMPDIR/daimos-primary-compiler-v326.XXXXXXXX")
passed=0
trap 'if [ "$passed" -eq 1 ]; then rm -rf "$work"; else echo "v326 diagnostics: $work" >&2; fi' EXIT
trap 'exit 1' HUP INT TERM
make_cmd=${MAKE:-make}
driver=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
cc1=$("$driver" -print-prog-name=cc1)
libgcc=$("$driver" -march=pdp6 -print-libgcc-file-name)
test -f "$cc1" && test -f "$libgcc"
case "$libgcc" in */pdp6/libgcc.a) ;; *) echo "wrong PDP-6 runtime: $libgcc" >&2; exit 1 ;; esac
# Each make reads the same source tree and target path. Build first with
# KCC, then GCC by default, then explicit KCC, then default GCC again.
for dir in kernel userland command; do
    case "$dir" in
        kernel)
            root=$DAIMOS_REPO/system/kernel
            build_arg=BUILD=$work/kernel
            target=$work/kernel/wall_clock.s
            stamp_dir=$work/kernel
            ;;
        userland)
            root=$DAIMOS_REPO/userland
            build_arg=BUILD_ROOT=$work/userland
            target=$work/userland/userland/check/libc/text.s
            stamp_dir=$work/userland/userland
            ;;
        command)
            root=$DAIMOS_REPO/userland
            build_arg=BUILD_ROOT=$work/command
            target=$work/command/userland/command-member/ECHO.dobj
            stamp_dir=$work/command/userland
            ;;
    esac
    asm=${target%.s}
    asm=${asm%.dobj}.s
    for compiler in kcc default kcc default; do
        if [ "$compiler" = default ]; then
            env -u MAKEFLAGS -u MFLAGS "$make_cmd" -C "$root" "$build_arg" "$target" \
                PDP10_PREFIX="$PDP10_PREFIX" > "$work/$dir-default.log" 2>&1
            test -f "$stamp_dir/.compiler-v326-gcc"
            test ! -f "$stamp_dir/.compiler-v326-kcc"
            # Kernel recipes are intentionally silent; inspect the emitted
            # GCC ABI directive rather than requiring a printed command.
            grep -Eq "^[[:space:]]*\.abi[[:space:]]+native71$" "$asm"
            if [ -f "$work/$dir-gcc.s" ]; then
                cmp "$asm" "$work/$dir-gcc.s"
            else
                cp "$asm" "$work/$dir-gcc.s"
            fi
            ! cmp -s "$asm" "$work/$dir-kcc.s"
        else
            env -u MAKEFLAGS -u MFLAGS "$make_cmd" -C "$root" "$build_arg" "$target" \
                COMPILER=kcc PDP10_PREFIX="$PDP10_PREFIX" > "$work/$dir-kcc.log" 2>&1
            test -f "$stamp_dir/.compiler-v326-kcc"
            test ! -f "$stamp_dir/.compiler-v326-gcc"
            if [ -f "$work/$dir-kcc.s" ]; then
                cmp "$asm" "$work/$dir-kcc.s"
            else
                cp "$asm" "$work/$dir-kcc.s"
            fi
        fi
    done
done
passed=1
echo 'daimos-primary-compiler-v326: PASS (GCC default, explicit KCC, 12 real compilations)'
