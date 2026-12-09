#!/bin/sh
set -eu

: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
: "${TMPDIR:?TMPDIR must be set}"

make_cmd=${MAKE:-make}
tag=daimos-proc-catch-session-v131
work=$(mktemp -d "$TMPDIR/$tag.XXXXXX")
echo "Session evidence: $work"
build="$work/build"
user="$work/user"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)

cleanup()
{
        [ "${KEEP_TEST:-0}" = 1 ] || rm -rf "$work"
}
trap cleanup EXIT HUP INT TERM
mkdir -p "$user"

cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
das="$PDP10_PREFIX/bin/das"
dlink="$PDP10_PREFIX/bin/dlink"

"$das" -C -F -O "$user/crt0.dobj" "$DAIMOS_REPO/userland/libc/crt0.s"
"$das" -C -F -O "$user/syscall.dobj" "$DAIMOS_REPO/userland/libc/syscall.s"
"$cc" -std=c99 -Os \
    -I"$DAIMOS_REPO/system/kernel/boot" \
    -I"$DAIMOS_REPO/system/kernel/core" \
    -I"$DAIMOS_REPO/system/kernel/drivers" \
    -I"$DAIMOS_REPO/system/kernel/fs" \
    -I"$DAIMOS_REPO/system/kernel/ipc" \
    -I"$DAIMOS_REPO/system/kernel/mm" \
    -I"$DAIMOS_REPO/system/kernel/modules" \
    -I"$DAIMOS_REPO/system/kernel/proc" \
    -I"$DAIMOS_REPO/system/kernel/storage" \
    -I"$DAIMOS_REPO/userland/libc" \
    -S "$self/daimos-proc-catch-session-20261208-v131.c" -o "$user/init.s"
"$das" -C -F -O "$user/init.dobj" "$user/init.s"
libgcc=$($cc -print-libgcc-file-name)
"$dlink" -b 020 -o "$user/init.dxr" -M "$user/init.map" \
    "$user/crt0.dobj" "$user/syscall.dobj" "$user/init.dobj" "$libgcc"
grep -Eq '^_start[[:space:]]+000020$' "$user/init.map" || {
        echo "$tag: INIT is not linked at logical 020" >&2
        exit 1
}

PATH="$PDP10_PREFIX/bin:$PATH" \
    "$make_cmd" -j8 -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build/system/boot/pdp6" \
    PDP10_PREFIX="$PDP10_PREFIX" PROC_BOOT_USERS=1 \
    SIMH_DPY_MODE=HEADLESS BOOT_PROFILE=full ROOT=disk BOOT_CORE_WORDS=0300000 SIMH_CPU_KWORDS=96 \
    SYSTEM_INIT_DXR="$user/init.dxr" >/dev/null
boot="$build/system/boot/pdp6"
# This test exercises session/TTY semantics through CTY only.  The unrelated
# color-scope graphical backends can crash SDL before INIT starts in headless
# Termux sessions; exclude them rather than changing kernel/simulator logic.
sed -i \
    -e 's/^set wcnsls .*/set wcnsls disabled/' \
    -e 's/^set ocnsls .*/set ocnsls disabled/' \
    "$boot/boot.ini"
"$self/../lib/daimos-simh-headless.sh" "$boot/boot.ini" "$boot/boot.headless.ini" 32986 46986
out="$work/simh.out"
set +e
(
        cd "$boot"
        TERM=dumb timeout -k 2s 25s stdbuf -o0 -e0 \
            "$PDP10_PREFIX/bin/pdp6" boot.headless.ini
) >"$out" 2>&1
rc=$?
set -e
if [ "$rc" -ne 0 ]; then
        cat "$out" >&2
        echo "$tag: simulator failed: $rc" >&2
        exit 1
fi
text=$(tr -d '\r\n' <"$out")
case "$text" in
*'<'*) text=${text#*<} ;;
*)
        cat "$out" >&2
        echo "$tag: test sentinel missing" >&2
        exit 1
        ;;
esac
case "$text" in
*'!'*)
        cat "$out" >&2
        echo "$tag: target process reported failure" >&2
        exit 1
        ;;
esac
case "$text" in
*'H'*'HALT'*) ;;
*)
        cat "$out" >&2
        echo "$tag: completion/HALT missing" >&2
        exit 1
        ;;
esac

printf '%s\n' "$tag: PASS (session-leader exit detaches TTY and HUPs running/stopped jobs; TTY reattach succeeds)"
