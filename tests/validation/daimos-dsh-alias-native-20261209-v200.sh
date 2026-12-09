#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-alias-native-v200.XXXXXX")
echo "Production alias evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" "$DAIMOS_REPO" <<'PY2'
from pathlib import Path
import sys
w,repo=map(Path,sys.argv[1:])
s=(repo/'userland/dsh/dsh_exec.c').read_text()
a=s.index('static int\ndsh_copy_range_v200(');b=s.index('/* All shell assignments',a)
split=s[a:b]
a=s.index('static int\ndsh_split_assignment(');b=s.index('static int\ndsh_parse_octal',a)
split+=s[a:b]
a=s.index('/* Keep stable slot indices');b=s.index('/* One authoritative builtin-name table',a)
find=s[a:b]
a=s.index('        if (builtin == DSH_BI_ALIAS) {');b=s.index('        return -1;\n}',a)
cases=s[a:b]
(w/'alias-v98.inc').write_text(split+find+"""
enum { DSH_BI_ALIAS, DSH_BI_UNALIAS };
static int test_alias(struct dsh_state *st,unsigned int argc,const kword_t *arg,int builtin)
{
        struct dsh_s6 name,value,argv[2];
        unsigned int i;
        int eq;
        if(argc==2U && dsh_s6_from_counted(&argv[1],arg))return 2;
"""+cases+"        return -1;\n}\n")
PY2
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc="$DSH_GCC"
flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
for emu in simh aap; do
    extra=; [ "$emu" != aap ] || extra=-DALIAS_CURATED
    "$cc" $flags $incs $extra -DALIAS_CAPACITY=14 -S "$base/../experiments/daimos-dsh-alias-bound-20261208-v98b.c" -o "$w/$emu.s"
    mode=go; [ "$emu" != aap ] || mode=step
    dir="$w/$emu"
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 150000000 --start 1000 --timeout 120 --workdir "$dir" --name alias_v200 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/$emu.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" "$DAIMOS_REPO/userland/libc/put-s6-v1.s" "$DAIMOS_REPO/userland/libc/s6_slice-v1.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
    echo "Production V200 alias $emu PASS"
    if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/alias_v200.report.txt"; fi
done
