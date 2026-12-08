#!/bin/sh
# Current PDP-6 shared PI4 (CTY/DCS/GE), actual three independent logins.
# Copy a clean, previously packed guest; never alter its original media.
set -eu
: "${PDP10_PREFIX:?}" "${TMPDIR:=$HOME/tmp}"
[ "$#" -ge 4 ] && [ "$#" -le 5 ] || exit 2
mode=${5:-concurrent}
case "$mode" in concurrent|sequential) ;; *) exit 2;; esac
src=$1
simh=$2
dcs_port=$3
ge_port=$4
w=$(mktemp -d "$TMPDIR/pi4-multitty-v91.XXXXXX")
echo "PI4 multi-TTY evidence: $w"
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$src/media/disk" > "$w/preflight.log" 2>&1
cp -a --reflink=auto "$src/media" "$src/extra-media" "$w/"
sed -e "s|$src|$w|g" -e "s/^attach -q dcs0 [0-9][0-9]*$/attach -q dcs0 $dcs_port/" -e "s/^attach -q ge0 [0-9][0-9]*$/attach -q ge0 $ge_port/" "$src/boot.ini" > "$w/boot-v91.ini"
mkfifo "$w/cty.in" "$w/dcs.in" "$w/ge.in"
exec 3<>"$w/cty.in"
exec 4<>"$w/dcs.in"
exec 5<>"$w/ge.in"
bp= dp= gp=
cleanup() {
    for p in "$dp" "$gp" "$bp"; do
        if [ -n "$p" ] && kill -0 "$p" 2>/dev/null; then
            kill "$p" 2>/dev/null || :; wait "$p" 2>/dev/null || :
        fi
    done
}
trap cleanup EXIT HUP INT TERM
"$src/pty" "$simh" "$w/boot-v91.ini" < "$w/cty.in" > "$w/cty.log" 2>&1 & bp=$!
"$src/tcp" 127.0.0.1 "$dcs_port" < "$w/dcs.in" > "$w/dcs.log" 2>&1 & dp=$!
"$src/tcp" 127.0.0.1 "$ge_port" < "$w/ge.in" > "$w/ge.log" 2>&1 & gp=$!
size() { wc -c < "$1" | tr -d ' '; }
await() {
    file=$1; pattern=$2; offset=$3; n=0
    while [ "$n" -lt "${limit:-1200}" ]; do
        if tail -c "+$((offset+1))" "$file" | tr -d '\r' | grep -Eq "$pattern"; then return 0; fi
        kill -0 "$bp" 2>/dev/null || break
        n=$((n+1)); sleep .1
    done
    echo "FAIL: $file expected $pattern" >&2; tail -30 "$file" >&2; exit 1
}
await "$w/cty.log" 'LOGIN: ' 0
await "$w/dcs.log" 'Connected to the PDP6 simulator DCS device' 0
await "$w/ge.log" 'Connected to the PDP6 simulator GE device' 0
for terminal in dcs ge; do
    o=$(size "$w/$terminal.log")
    if [ "$terminal" = dcs ]; then printf '\r' >&4; else printf '\r' >&5; fi
    await "$w/$terminal.log" 'LOGIN: ' "$o"
done
printf 'ROOT\r' >&3; await "$w/cty.log" '^# ' 0
printf 'ROOT\r' >&4; await "$w/dcs.log" '^# ' 0
printf 'ROOT\r' >&5; await "$w/ge.log" '^# ' 0
echo 'PASS three independent PI4 logins'
limit=250
# Start concurrent native external commands; check executed output, not echo.
for round in 1 2 3; do
    co=$(size "$w/cty.log"); doff=$(size "$w/dcs.log"); goff=$(size "$w/ge.log")
    printf 'TRUE; ECHO CTYV91-%s\r' "$round" >&3
    if [ "$mode" = sequential ]; then await "$w/cty.log" "^CTYV91-$round$" "$co"; fi
    printf 'TRUE; ECHO DCSV91-%s\r' "$round" >&4
    if [ "$mode" = sequential ]; then await "$w/dcs.log" "^DCSV91-$round$" "$doff"; fi
    printf 'TRUE; ECHO GEV91-%s\r' "$round" >&5
    await "$w/cty.log" "^CTYV91-$round$" "$co"
    await "$w/dcs.log" "^DCSV91-$round$" "$doff"
    await "$w/ge.log" "^GEV91-$round$" "$goff"
    for t in cty dcs ge; do
        case "$t" in cty) wrong='DCSV91|GEV91';; dcs) wrong='CTYV91|GEV91';; ge) wrong='CTYV91|DCSV91';; esac
        if tr -d '\r' < "$w/$t.log" | grep -Eq "^($wrong)-[123]$"; then
            echo "FAIL crossed output $t" >&2; exit 1
        fi
    done
    echo "PASS $mode CTY/DCS/GE round $round"
done
printf 'HALT\r' >&4
# Orderly guest shutdown must return SIMH and leave private root clean.
n=0
while kill -0 "$bp" 2>/dev/null && [ "$n" -lt 1200 ]; do n=$((n+1)); sleep .1; done
if kill -0 "$bp" 2>/dev/null; then echo "FAIL: HALT timeout" >&2; exit 1; fi
wait "$bp"; bp=
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$w/media/disk" > "$w/postflight.log" 2>&1
tail -2 "$w/postflight.log"
echo 'PASS shared PI4 terminal routing and orderly shutdown'
