#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
w=$(mktemp -d "$TMPDIR/dsh-expansion-reuse-test-v114.XXXXXX")
echo "Expansion reuse evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
sed '/        const struct dsh_s6 \*arg0;/d; /        const struct dsh_s6 \*args;/d' "$DAIMOS_REPO/userland/dsh/dsh.h" > "$w/dsh.h"
incs="-I$w -I$base -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
python3 - "$base" "$w" <<'PY'
from pathlib import Path
import sys
base,w=map(Path,sys.argv[1:])
for name,src in (('old','daimos-dsh-executor-reuse-20261208-v108.c'),('new','daimos-dsh-executor-expansion-reuse-20261208-v114.c')):
 s=(base/src).read_text()
 d=w/name;d.mkdir()
 a=s.index('#define DSH_ARGV_LOCAL_WORDS');b=s.index('/* Native arena helpers',a)
 c=s.index('static int\ndsh_has_wild(');e=s.index('\nstatic int\ndsh_path_join',c)
 (d/'argv-under-test.h').write_text(s[a:b]+'extern int dsh_argv_insert(struct dsh_argv *,int,const struct dsh_s6 *);\nextern void dsh_argv_erase(struct dsh_argv *,int);\n'+s[c:e])
 a=s.index('static int\ndsh_expand_node_argv(');b=s.index('\nstatic int\ndsh_exec_simple_expanded',a)
 (d/'expand-under-test.h').write_text(s[a:b])
PY
for compiler in gcc kcc; do
    if [ "$compiler" = gcc ]; then cc="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else cc=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$cc" $flags $incs -S "$base/daimos-dsh-expansion-20261208-v100.c" -o "$w/$compiler-env.s"
    for variant in old new; do
        extra=; [ "$variant" = old ] || extra=-DDSH_REUSE_V114
        "$cc" $flags -I"$w/$variant" $incs $extra -S "$base/daimos-dsh-expansion-reuse-test-20261208-v114.c" -o "$w/$compiler-$variant.s"
        for emu in simh aap; do
            mode=go; [ "$emu" != aap ] || mode=step
            dir="$w/$compiler-$variant-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --start 1000 --timeout 120 --workdir "$dir" --name expansion_v114 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$compiler-$variant.s" "$w/$compiler-env.s" "$base/daimos-dsh-argv-native-20261208-v87.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" "$DAIMOS_REPO/userland/libc/uint-s6-v1.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$compiler $variant $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/expansion_v114.report.txt"; fi
        done
    done
done
