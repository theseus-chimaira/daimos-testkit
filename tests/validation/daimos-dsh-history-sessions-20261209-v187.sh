#!/bin/sh
# Reuse a CLEAN diagnostic guest with known persistent history. Two real
# logins on CTY and DCS write to the same file. Each round submits both
# commands before waiting for either; output and exact on-disk records
# must agree. Reboot the same private media using new network ports.
set -eu
: "${PDP10_PREFIX:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
[ "$#" -eq 3 ] || exit 2
src=$1; dcs=$2; ge=$3
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH= cd -- "$base/../.." && pwd)
w=$(mktemp -d "$TMPDIR/dsh-history-sessions-v187.XXXXXXXX")
echo "History sessions evidence: $w"
d6fsck -n 4 -d "$src/media/disk"
cp -a --reflink=auto "$src/media" "$src/extra-media" "$w/"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" "$root/tools/d6fs-extract-path.c" -o "$w/extract"
"$w/extract" "$w/media/disk" /.DSH_HISTORY "$w/before.bin"
sed -e "s|$src|$w|g" -e "s/^attach -q dcs0 [0-9][0-9]*$/attach -q dcs0 $dcs/" -e "s/^attach -q ge0 [0-9][0-9]*$/attach -q ge0 $ge/" "$src/boot.ini" > "$w/boot.ini"
mkfifo "$w/cty.in" "$w/dcs.in"
exec 3<>"$w/cty.in"; exec 4<>"$w/dcs.in"
bp= dp=
cleanup() {
    for p in "$dp" "$bp"; do
        if [ -n "$p" ] && kill -0 "$p" 2>/dev/null; then
            kill "$p" 2>/dev/null || :; wait "$p" 2>/dev/null || :
        fi
    done
}
trap cleanup EXIT HUP INT TERM
"$src/pty" "$PDP10_PREFIX/bin/pdp6" "$w/boot.ini" < "$w/cty.in" > "$w/cty.log" 2>&1 & bp=$!
"$src/tcp" 127.0.0.1 "$dcs" < "$w/dcs.in" > "$w/dcs.log" 2>&1 & dp=$!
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
o=$(size "$w/dcs.log"); printf '\r' >&4; await "$w/dcs.log" 'LOGIN: ' "$o"
printf 'ROOT\r' >&3; await "$w/cty.log" '^# ' 0
printf 'ROOT\r' >&4; await "$w/dcs.log" '^# ' 0
echo 'PASS two independent history sessions'
limit=400
# Distinct literal records with no external process or parser-size stress.
for round in 1 2 3 4 5 6 7 8; do
    co=$(size "$w/cty.log"); doff=$(size "$w/dcs.log")
    printf 'ECHO HC187-%s\r' "$round" >&3
    printf 'ECHO HD187-%s\r' "$round" >&4
    await "$w/cty.log" "^HC187-$round$" "$co"
    await "$w/dcs.log" "^HD187-$round$" "$doff"
    await "$w/cty.log" '^# ' "$co"
    await "$w/dcs.log" '^# ' "$doff"
    echo "PASS append round $round"
done
printf 'HALT\r' >&4
n=0
while kill -0 "$bp" 2>/dev/null && [ "$n" -lt 1200 ]; do n=$((n+1)); sleep .1; done
if kill -0 "$bp" 2>/dev/null; then echo 'FAIL: HALT timeout' >&2; exit 1; fi
wait "$bp"; bp=
cleanup; dp=
for f in cty dcs; do
    if grep -aE 'HISTFILE (WRITE FAILED|OUTCOME UNKNOWN|DAMAGED|CHECK FAILED)' "$w/$f.log"; then exit 1; fi
done
d6fsck -n 4 -d "$w/media/disk"
"$w/extract" "$w/media/disk" /.DSH_HISTORY "$w/after.bin"
python3 - "$w" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1]);before=(p/'before.bin').read_bytes();after=(p/'after.bin').read_bytes()
assert after.startswith(before), 'committed prefix changed'
raw=after[len(before):];assert len(raw)%8==0
words=[int.from_bytes(raw[i:i+8],'little') for i in range(0,len(raw),8)]
pos=0;records=[]
while pos<len(words):
    h=words[pos];pos+=1;n=h&((1<<30)-1);assert h>>30==1 and n<=180
    count=(n+5)//6;assert pos+count<=len(words)
    records.append(''.join(chr(32+((words[pos+i//6]>>(30-6*(i%6)))&63)) for i in range(n)))
    pos+=count
for round in range(1,9):
    assert sorted(records[2*(round-1):2*round])==[f'ECHO HC187-{round}',f'ECHO HD187-{round}'],records
assert records[16:]==['HALT'],records
(p/'records.txt').write_text('\n'.join(records)+'\n')
print('PASS 16 whole ordered session records and HALT, unchanged committed prefix')
PY
# A new login must find a record of the other session on disk. The last
# durable record is HALT, so use age2 (the final ECHO) instead of age1.
sh "$base/../lib/daimos-simh-headless.sh" "$w/boot.ini" "$w/reboot.ini" "$((dcs+1))" "$((ge+1))"
cat > "$w/reboot.probes" <<'PROBES'
probe persisted-other-session
command !2
line ^H[CD]187-8$
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
sh "$root/tools/daimos-simh-harness.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$w/reboot.ini" --pty-run "$src/pty" --tcp-run "$src/tcp" --dcs-port "$((dcs+1))" --login ROOT --probes "$w/reboot.probes" --work-dir "$w/reboot-run" --markdown-report "$w/reboot.md" --boot-timeout 120 --timeout 40
d6fsck -n 4 -d "$w/media/disk"
echo 'PASS concurrent shell sessions and reboot recall'
