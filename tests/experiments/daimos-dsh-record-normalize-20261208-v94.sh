#!/bin/sh
# Test actual V93/V94 normalization code, no replacement implementation.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-record-normalize-v94.XXXXXX")
echo "Record normalization evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" "$base" <<'PY'
from pathlib import Path
import sys
w,base=map(Path,sys.argv[1:]);s=(base/'daimos-dsh-executor-20261208-v93.c').read_text();a=s.index('static void\ndsh_record_path(');b=s.index('static int\ndsh_open_node_fds(',a)
old=s[a:b].replace('dsh_record_path(const kword_t *record)','normalize(const kword_t *record, kword_t *dsh_path_record)')
s=(base/'daimos-dsh-executor-20261208-v94.c').read_text();a=s.index('static void\ndsh_plain_record(');b=s.index('static int\ndsh_open_node_fds(',a)
new=s[a:b].replace('dsh_plain_record(', 'normalize(')
(w/'old.inc').write_text(old);(w/'new.inc').write_text(new)
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for v in old new; do
        cp "$w/$v.inc" "$w/normalize-v94.inc"
        "$c" $flags $incs -S "$base/daimos-dsh-record-normalize-20261208-v94.c" -o "$w/$cc-$v.s"
        for emu in simh aap; do
            mode=go; [ "$emu" != aap ] || mode=step
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --start 1000 --timeout 120 --workdir "$w/$cc-$v-$emu" --name normalize_v94 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$cc-$v.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$cc-$v-$emu.log" 2>&1 || { tail -30 "$w/$cc-$v-$emu.log"; exit 1; }
            echo "$cc $v $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$w/$cc-$v-$emu/normalize_v94.report.txt"; fi
        done
    done
done
