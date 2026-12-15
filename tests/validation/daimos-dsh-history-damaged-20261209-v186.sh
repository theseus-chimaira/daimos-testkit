#!/bin/sh
# Private source-matched kernel and explicit diagnostic DSH. Start with a
# valid record followed by an incomplete record; both boots must preserve
# the exact original file, including the damaged suffix. No release claim.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
root=$(CDPATH= cd -- "$base/../.." && pwd)
w=$(mktemp -d "$TMPDIR/dsh-history-damaged-v186.XXXXXXXX")
echo "History damage evidence: $w"
python3 - "$w/damaged.bin" <<'PY'
from pathlib import Path
import sys
s='ECHO SAFE186';words=[(1<<30)|len(s)]
for i in range(0,len(s),6):
    words.append(sum((ord(ch)-32)<<(30-6*j) for j,ch in enumerate(s[i:i+6])))
words += [(1<<30)|18,0o123456701234] # missing two payload words
Path(sys.argv[1]).write_bytes(b''.join(n.to_bytes(8,'little') for n in words))
PY
old=$EDCORE_PREBUILT_BUILD
mkdir "$w/media"; cp -a "$old/drum" "$w/media/"; cp -a "$old/media" "$w/extra-media"
make -s -C "$DAIMOS_REPO/system/boot/pdp6" -f Makefile -f "$base/../lib/daimos-d6fs-repack-v183.mk" record-cut-repack-v182 \
 BUILD="$old" BOOT_PROFILE=full ROOT=disk COMPILER=kcc BOOT_CORE_WORDS=0300000 SIMH_CPU_KWORDS=96 DSH_PROFILE=standard \
 DISK_DIR="$w/media/disk" SYSTEM_DSH_DXR="$EDCORE_DSH_OVERRIDE" D6FS_EXTRA_ARGS="-f /.DSH_HISTORY:$w/damaged.bin:666:binwords" > "$w/pack.log" 2>&1
for relay in pty tcp; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror "$root/tools/$relay-run-v1.c" -o "$w/$relay"
done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -I"${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}" "$root/tools/d6fs-extract-path.c" -o "$w/extract"
dcs=${HISTORY_DAMAGE_DCS_PORT:-32984}; ge=${HISTORY_DAMAGE_GE_PORT:-46984}
sh "$base/../lib/daimos-simh-headless.sh" "$old/boot.ini" "$w/headless.ini" "$dcs" "$ge"
sed -e "s|$old/disk/|$w/media/disk/|g" -e "s|$old/drum/|$w/media/drum/|g" -e "s|$old/media/|$w/extra-media/|g" -e "s|$old/boot.simh.log|$w/boot.simh.log|g" "$w/headless.ini" > "$w/boot.ini"
cat > "$w/first.probes" <<'PROBES'
probe damaged-before-first-write
command ECHO LOCAL186
line ^LOCAL186$
contains HISTFILE DAMAGED; VALID PREFIX LOADED
not_contains HISTFILE OUTCOME UNKNOWN
end
probe prefix-after-local-command
command !2
line ^SAFE186$
end
probe local-recall
command !2
line ^LOCAL186$
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
cat > "$w/reboot.probes" <<'PROBES'
probe valid-prefix-after-reboot
command !1
line ^SAFE186$
contains HISTFILE DAMAGED; VALID PREFIX LOADED
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
check_file() {
    d6fsck -n 4 -d "$w/media/disk"
    "$w/extract" "$w/media/disk" /.DSH_HISTORY "$w/$1.bin"
    cmp "$w/damaged.bin" "$w/$1.bin"
}
run() {
    sh "$root/tools/daimos-simh-harness.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$2" --pty-run "$w/pty" --tcp-run "$w/tcp" --dcs-port "$3" --login ROOT --probes "$w/$1.probes" --work-dir "$w/$1-run" --markdown-report "$w/$1.md" --boot-timeout 120 --timeout 40
}
check_file before
run first "$w/boot.ini" "$dcs"
check_file after-first
sh "$base/../lib/daimos-simh-headless.sh" "$w/boot.ini" "$w/reboot.ini" "$((dcs+1))" "$((ge+1))"
run reboot "$w/reboot.ini" "$((dcs+1))"
check_file after-reboot
echo 'History damaged suffix and valid prefix exact across two orderly boots: PASS'
