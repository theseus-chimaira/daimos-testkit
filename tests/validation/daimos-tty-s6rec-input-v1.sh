#!/bin/sh
set -eu

: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
: "${TMPDIR:?TMPDIR must be set}"

host_cc=${HOST_CC:-cc}
tag=daimos-tty-s6rec-input-v1
lowmem=${DAIMOS_TTY_LOWMEM_V20261210_6:-0}
core_kw=${DAIMOS_TTY_CORE_KWORDS_V20261210_7:-32}
case "$core_kw" in 32) core=0100000; overlap=1;; 64) core=0200000; overlap=0;; *) exit 2;; esac
if test "$lowmem" = 1; then tag=daimos-tty-drain-v20261210_6; fi
work="$TMPDIR/$tag-$$"
build="$work/build"
user="$work/user"
pty="$work/pty-run"
out="$work/simh.out"
fifo="$work/simh.in"
child=

cleanup()
{
        if [ -n "$child" ] && kill -0 "$child" 2>/dev/null; then
                kill "$child" 2>/dev/null || true
                wait "$child" 2>/dev/null || true
        fi
        exec 3>&- 2>/dev/null || true
        if test "${KEEP_TEST:-0}" = 1; then echo "Evidence: $work" >&2; else rm -rf "$work"; fi
}
trap cleanup EXIT HUP INT TERM
mkdir -p "$user"
cc="$PDP10_PREFIX/bin/pdp10-dec-none-gcc"
das="$PDP10_PREFIX/bin/das"
dlink="$PDP10_PREFIX/bin/dlink"

"$host_cc" -std=c99 -O2 -Wall -Wextra -o "$pty" \
    "$(dirname "$0")/../../tools/pty-run-v1.c"
extra=
if test "$lowmem" = 1; then extra=-DDAIMOS_TTY_DRAIN_V20261210_6; fi
"$cc" -std=c99 -Os $extra \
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
    -S "$(dirname "$0")/daimos-tty-s6rec-input-v1.c" -o "$user/init.s"
"$das" -C -F -O "$user/init.dobj" "$user/init.s"
"$das" -C -F -O "$user/crt0.dobj" "$DAIMOS_REPO/userland/libc/crt0.s"
"$das" -C -F -O "$user/syscall.dobj" "$DAIMOS_REPO/userland/libc/syscall.s"
libgcc=$($cc -print-libgcc-file-name)
"$dlink" -b 020 -o "$user/init.dxr" -M "$user/init.map" \
    "$user/crt0.dobj" "$user/syscall.dobj" "$user/init.dobj" "$libgcc"

boot="$build/system/boot/pdp6"
if test "$lowmem" = 1; then
        # Same real Stage1 and disposable D6FS fixture as the V5 boot test;
        # avoid pulling unrelated DSH and native tools into this regression.
        export PATH="$PDP10_PREFIX/bin:$PATH"
        make -s -C "$DAIMOS_REPO/system/boot/pdp6" BUILD="$boot" \
            DAIMOS_MACHINE=pdp6 COMPILER=gcc BOOT_PROFILE=lowmem ROOT=disk \
            BOOT=dsk BOOT_CORE_WORDS="$core" KINIT_OVERLAP_BOOT_V20261210_5="$overlap" \
            "$boot/kinit.lowmem.words" "$boot/stage1-dsk.pt"
        disk="$boot/disk"
        mkdir -p "$disk"
        mkdsk -n 4 -m clean -p "$boot/kinit.lowmem.words" -o "$disk" \
            --d6fs-layout --logstore-blocks 0400 --badmap-blocks 0 \
            --swap-tail-blocks 0400 --spare-blocks 0 \
            --member-sectors 0130000,0130000,0130000,0130000 >/dev/null
        mkd6fs -n 4 -d "$disk" -D /SYSTEM:0555 \
            -f "/SYSTEM/INIT:$user/init.dxr:555:dxr" >/dev/null
        logstore -n 4 -d "$disk" --init >/dev/null
        cat > "$boot/boot.ini" <<SIMH
set cpu ${core_kw}k
deposit SW 1
set pclk enabled
set pclk REALTIME
set ptr enabled
set dsk enabled
set dp enabled
set dct enabled
set dr enabled
set dcs enabled
set dcs lines=8
set ge enabled
set ge ascii
set dpy HEADLESS
set dpy enabled
deposit 020 710600000060
deposit 021 710740000010
deposit 022 254000000021
deposit 023 710440000026
deposit 024 710740000010
deposit 025 254000000024
deposit 026 000000000000
deposit 027 254000000021
attach -q ptr $boot/stage1-dsk.pt
deposit ptr time 1
attach -q dsk0 $disk/dsk0.dsk
attach -q dsk1 $disk/dsk1.dsk
attach -q dsk2 $disk/dsk2.dsk
attach -q dsk3 $disk/dsk3.dsk
go 020
exit
SIMH
else
PATH="$PDP10_PREFIX/bin:$PATH" make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build/system/boot/pdp6" PDP10_PREFIX="$PDP10_PREFIX" \
    PROC_BOOT_USERS=1 SYSTEM_INIT_DXR="$user/init.dxr" >/dev/null

boot="$build/system/boot/pdp6"
fi
mkfifo "$fifo"
exec 3<>"$fifo"
(
        cd "$boot"
        TERM=dumb exec "$pty" "$PDP10_PREFIX/bin/pdp6" boot.ini \
            <"$fifo" >"$out" 2>&1
) &
child=$!

log_size()
{
        if [ -f "$out" ]; then
                wc -c < "$out" | tr -d ' '
        else
                echo 0
        fi
}

wait_new()
{
        pattern=$1
        start=$2
        i=0
        while [ "$i" -lt 300 ]; do
                if tail -c "+$((start + 1))" "$out" 2>/dev/null | \
                        grep -F "$pattern" >/dev/null 2>&1; then
                        return 0
                fi
                # The last marker can be written between the log check
                # and process exit. Recheck the completed log before
                # reporting a missing phase; later checks still require
                # successful simulator exit and no target error marker.
                if ! kill -0 "$child" 2>/dev/null; then
                        tail -c "+$((start + 1))" "$out" 2>/dev/null | \
                                grep -F "$pattern" >/dev/null 2>&1
                        return $?
                fi
                sleep 0.1
                i=$((i + 1))
        done
        return 1
}

wait_new '<A' 0 || { cat "$out" >&2; echo "$tag: A missing" >&2; exit 1; }
start=`log_size`
printf 'abc\r' >&3
wait_new '<B' "$start" || { cat "$out" >&2; echo "$tag: B missing" >&2; exit 1; }
start=`log_size`
printf 'hello\r' >&3
wait_new '<C' "$start" || { cat "$out" >&2; echo "$tag: C missing" >&2; exit 1; }
start=`log_size`
printf '\r' >&3
wait_new '<D' "$start" || { cat "$out" >&2; echo "$tag: D missing" >&2; exit 1; }
start=`log_size`
printf '\004' >&3
wait_new '<E' "$start" || { cat "$out" >&2; echo "$tag: E missing" >&2; exit 1; }
start=`log_size`
printf 'z\004' >&3
if test "$lowmem" = 1; then
        wait_new '<F' "$start" || { cat "$out" >&2; exit 1; }
        start=$(log_size); printf 'abc\r' >&3
        wait_new '<G' "$start" || { cat "$out" >&2; exit 1; }
        start=$(log_size); printf 'z\004' >&3
        wait_new '<H' "$start" || { cat "$out" >&2; exit 1; }
        start=$(log_size); printf '\004' >&3
fi
wait_new '<P' "$start" || { cat "$out" >&2; echo "$tag: completion missing" >&2; exit 1; }

set +e
wait "$child"
rc=$?
set -e
child=
if [ "$rc" -ne 0 ]; then
        cat "$out" >&2
        echo "$tag: simulator failed: $rc" >&2
        exit 1
fi
case "$(tr -d '\r\n' <"$out")" in
*'!'*) cat "$out" >&2; echo "$tag: target failure" >&2; exit 1 ;;
*'P'*'HALT'*) ;;
*) cat "$out" >&2; echo "$tag: HALT missing" >&2; exit 1 ;;
esac
printf '%s\n' "$tag: PASS (cooked S6REC input, retry, empty/^D, RAW rejection, lowmem MonitorFS paths)"
