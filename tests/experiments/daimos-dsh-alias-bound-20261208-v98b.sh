#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-alias-bound-v98b.XXXXXX")
echo "Alias bound evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" "$base" <<'PY'
from pathlib import Path
import sys
w,base=map(Path,sys.argv[1:]);
for v,cap in ((94,24),(98,14)):
 s=(base/('daimos-dsh-executor-20261208-v%d.c'%v)).read_text()
 a=s.index('static int\ndsh_copy_range(');b=s.index('/* Bare assignment',a) if v==98 else s.index('/* Numeric builtins',a)
 split=s[a:b];a=s.index('/* Keep stable slot indices');b=s.index('/* One authoritative builtin-name table',a);find=s[a:b]
 a=s.index('        case DSH_BI_ALIAS:');b=s.index('        default: return -1;',a);cases=s[a:b]
 (w/('alias-%d.inc'%v)).write_text(split+find+'\nenum { DSH_BI_ALIAS, DSH_BI_UNALIAS };\nstatic int test_alias(struct dsh_state *st,unsigned int argc,const kword_t *arg,int builtin)\n{\nstruct dsh_s6 name,value,word;\nint i,eq;\nswitch(builtin){\n'+cases+'default:return -1;\n}\n}\n')
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for v in 94 98; do
        cap=24; [ "$v" != 98 ] || cap=14
        cp "$w/alias-$v.inc" "$w/alias-v98.inc"
        for emu in simh aap; do
            extra=; [ "$emu" != aap ] || extra=-DALIAS_CURATED
            "$c" $flags $incs $extra -DALIAS_CAPACITY=$cap -S "$base/daimos-dsh-alias-bound-20261208-v98b.c" -o "$w/$cc-$v-$emu.s"
            mode=go; [ "$emu" != aap ] || mode=step
            dir="$w/$cc-$v-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 150000000 --start 1000 --timeout 120 --workdir "$dir" --name alias_v98 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$cc-$v-$emu.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" "$DAIMOS_REPO/userland/libc/put-s6-v1.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$cc V$v $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/alias_v98.report.txt"; fi
        done
    done
done
