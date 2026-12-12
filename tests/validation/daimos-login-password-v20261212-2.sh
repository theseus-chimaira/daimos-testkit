#!/bin/sh
set -eu

: "${PDP10_PREFIX:?PDP10_PREFIX must be set}"
: "${DAIMOS_REPO:?DAIMOS_REPO must be set}"
: "${TMPDIR:?TMPDIR must be set}"

make_cmd=${MAKE:-make}
host_cc=${HOST_CC:-cc}
tag=daimos-login-password-v20261212-2
work=$(mktemp -d "$TMPDIR/$tag.XXXXXX")
echo "$tag evidence: $work"
build=${LOGIN_PRIVATE_BUILD_ROOT:-"$work/build"}
pty="$work/pty-run"
out="$work/simh.out"
fifo="$work/simh.in"
inittab="$work/inittab"
passwd="$work/passwd"
child=

cleanup()
{
        if [ -n "$child" ] && kill -0 "$child" 2>/dev/null; then
                kill "$child" 2>/dev/null || true
                wait "$child" 2>/dev/null || true
        fi
        exec 3>&- 2>/dev/null || true
        : # Keep private fixture and output for diagnosis.
}
trap cleanup EXIT HUP INT TERM
mkdir -p "$work"

cat >"$inittab" <<'EOT'
0:RESPWN:/SYSTEM/EXEC/LOGIN
EOT
cat >"$passwd" <<'EOT'
TEST:SECRET:1:1:/TEMP:/SYSTEM/EXEC/DSH
EOT
if [ "${LOGIN_EXTENDED:-0}" = 1 ]; then
        long_name=$(printf '%031d' 0 | tr 0 L)
        long_pass=$(printf '%063d' 0 | tr 0 A)
        printf '%s:%s:1:1:/TEMP:/SYSTEM/EXEC/DSH\n' "$long_name" "$long_pass" >> "$passwd"
        printf '%s\n' 'ROOT::0:0:/:/SYSTEM/EXEC/DSH' >> "$passwd"
fi

"$host_cc" -std=c99 -O2 -Wall -Wextra -o "$pty" \
        "$(dirname "$0")/../../tools/pty-run-v1.c"
"$make_cmd" -j4 -C "$DAIMOS_REPO/userland" build COMPILER=gcc DSH_PROFILE=minimal \
        BUILD_ROOT="$build" PDP10_PREFIX="$PDP10_PREFIX" >/dev/null
PATH="$PDP10_PREFIX/bin:$PATH" \
    "$make_cmd" -j4 -C "$DAIMOS_REPO/system/boot/pdp6" image \
        COMPILER=gcc DSH_PROFILE=minimal BOOT_PROFILE=full ROOT=disk \
        BOOT_CORE_WORDS=0300000 SIMH_CPU_KWORDS=96 \
        DAS_REPO="${DAS_REPO:-$HOME/git/das}" KCC_REPO="${KCC_REPO:-$HOME/git/kcc}" \
        BUILD="$build/system/boot/pdp6" \
        USERLAND_BUILD_ROOT="$build" PDP10_PREFIX="$PDP10_PREFIX" \
        PROC_BOOT_USERS=1 SYSTEM_INITTAB_TEXT="$inittab" \
        SYSTEM_PASSWD_TEXT="$passwd" >/dev/null
boot="$build/system/boot/pdp6"
"$(dirname "$0")/../lib/daimos-simh-headless.sh" "$boot/boot.ini" \
        "$work/headless.ini" "${LOGIN_DCS_PORT:-32919}" "${LOGIN_GE_PORT:-46919}"
if [ "${LOGIN_EXTENDED:-0}" = 1 ]; then
        # Exercise the existing unset-UTC LOGIN -> DATE -> EXEC contract.
        sed -i 's/^set pclk enabled$/set pclk disabled/' "$work/headless.ini"
fi

mkfifo "$fifo"
exec 3<>"$fifo"
(
        cd "$boot"
        TERM=dumb exec "$pty" -r "${LOGIN_SIMH:-$PDP10_PREFIX/bin/pdp6}" "$work/headless.ini" \
                <"$fifo" >"$out" 2>&1
) &
child=$!

log_size()
{
        if [ -f "$out" ]; then wc -c <"$out" | tr -d ' '; else echo 0; fi
}

wait_new()
{
        pattern=$1
        start=$2
        ticks=${3:-500}
        i=0
        while [ "$i" -lt "$ticks" ]; do
                if tail -c "+$((start + 1))" "$out" 2>/dev/null | \
                        grep -F "$pattern" >/dev/null 2>&1; then
                        return 0
                fi
                kill -0 "$child" 2>/dev/null || return 1
                sleep 0.1
                i=$((i + 1))
        done
        return 1
}

wait_new 'LOGIN: ' 0 || {
        cat "$out" >&2
        echo "$tag: login prompt missing" >&2
        exit 1
}
if [ "${LOGIN_EXTENDED:-0}" = 1 ]; then
        start=$(log_size)
        printf '%sX\r' "$long_name" >&3
        wait_new 'LOGIN INCORRECT' "$start" && wait_new 'LOGIN: ' "$start" || {
                cat "$out" >&2; echo "$tag: overlong username not rejected" >&2; exit 1;
        }
        start=$(log_size)
        printf '%s\r' "$long_name" >&3
        wait_new 'PASSWORD: ' "$start" || { cat "$out" >&2; exit 1; }
        start=$(log_size)
        printf '%sX\r' "$long_pass" >&3
        wait_new 'LOGIN INCORRECT' "$start" && wait_new 'LOGIN: ' "$start" || {
                cat "$out" >&2; echo "$tag: overlong password not rejected" >&2; exit 1;
        }
        start=$(log_size)
        printf '%s\r' "$long_name" >&3
        wait_new 'PASSWORD: ' "$start" || { cat "$out" >&2; exit 1; }
        start=$(log_size)
        printf '%s\r' "$long_pass" >&3
        wait_new 'DSH V1' "$start" || { cat "$out" >&2; echo "$tag: maximum length failed" >&2; exit 1; }
        start=$(log_size)
        printf 'EXIT\r' >&3
        wait_new 'LOGIN: ' "$start" || { cat "$out" >&2; exit 1; }
        start=$(log_size)
        printf 'ROOT\r' >&3
        wait_new 'UTC (YYYY-MM-DD HH:MM:SS): ' "$start" || {
                cat "$out" >&2; echo "$tag: root DATE prompt missing" >&2; exit 1;
        }
        start=$(log_size)
        printf '2026-10-28 13:42:05\r' >&3
        wait_new 'DSH V1' "$start" || { cat "$out" >&2; echo "$tag: DATE did not continue to DSH" >&2; exit 1; }
        echo "$tag: extended PASS (31/63 limits, overlong refusal, root empty password, DATE)"
        exit 0
fi
start=`log_size`
printf 'TEST\r' >&3
wait_new 'PASSWORD: ' "$start" || {
        cat "$out" >&2
        echo "$tag: nonempty password did not prompt" >&2
        exit 1
}
fail_start=`log_size`
printf 'WRONG\r' >&3
wait_new 'LOGIN INCORRECT' "$fail_start" || {
        cat "$out" >&2
        echo "$tag: wrong password was not rejected generically" >&2
        exit 1
}
case "`tail -c "+$((fail_start + 1))" "$out" 2>/dev/null`" in
*WRONG*)
        cat "$out" >&2
        echo "$tag: password input was echoed" >&2
        exit 1
        ;;
esac
wait_new 'LOGIN: ' "$fail_start" || {
        cat "$out" >&2
        echo "$tag: login did not reprompt after failure" >&2
        exit 1
}
start=`log_size`
printf 'TEST\r' >&3
wait_new 'PASSWORD: ' "$start" || {
        cat "$out" >&2
        echo "$tag: second password prompt missing" >&2
        exit 1
}
start=`log_size`
printf 'SECRET\r' >&3
wait_new 'DSH V1' "$start" || {
        cat "$out" >&2
        echo "$tag: correct password did not enter DSH" >&2
        exit 1
}
case "`tail -c "+$((start + 1))" "$out" 2>/dev/null`" in
*SECRET*)
        cat "$out" >&2
        echo "$tag: correct password was echoed" >&2
        exit 1
        ;;
esac
start=`log_size`
printf 'PWD\r' >&3
wait_new '/TEMP' "$start" || {
        cat "$out" >&2
        echo "$tag: configured home directory was not entered" >&2
        exit 1
}
start=`log_size`
printf 'TOUCH /CONFIG/UID-DROP-CHECK\r' >&3
wait_new 'TOUCH: /CONFIG/UID-DROP-CHECK' "$start" || {
        cat "$out" >&2
        echo "$tag: non-root account retained write privilege" >&2
        exit 1
}

start=$(log_size)
printf 'ECHO $HOME $USER $LOGNAME $SHELL $PATH\r' >&3
wait_new '/TEMP TEST TEST /SYSTEM/EXEC/DSH /SYSTEM/EXEC:/OPTION/BASE/EXEC' "$start" || {
        cat "$out" >&2
        echo "$tag: EXEC environment mismatch" >&2
        exit 1
}
start=$(log_size)
printf 'EXIT\r' >&3
wait_new 'LOGIN: ' "$start" || {
        cat "$out" >&2
        echo "$tag: LOGIN did not respawn" >&2
        exit 1
}

printf '%s\n' "$tag: PASS (password/no-echo, home cwd, UID/GID drop, environment, respawn)"
