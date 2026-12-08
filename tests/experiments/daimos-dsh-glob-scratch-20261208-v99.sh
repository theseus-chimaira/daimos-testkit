#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-glob-scratch-v99.XXXXXX")
echo "Glob scratch evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" "$base" "$DAIMOS_REPO" <<'PY'
from pathlib import Path
import sys
w,base,repo=map(Path,sys.argv[1:]);header=(repo/'userland/dsh/dsh.h').read_text();marker='union dsh_transient_v43 {\n';assert header.count(marker)==1
(w/'dsh.h').write_text(header.replace(marker,(base/'daimos-dsh-glob-scratch-20261208-v99.h').read_text()+'\n'+marker+'        struct dsh_glob_scratch_v99 glob;\n'))
for v in (98,99):
 s=(base/('daimos-dsh-executor-20261208-v%d.c'%v)).read_text();a=s.index('static int\ndsh_alias_find(');b=s.index('/* One authoritative builtin-name table',a);find=s[a:b];a=s.index('static int\ndsh_wild_match(',s.index('/* Match the deliberately small'));b=s.index('static void\ndsh_builtin_fds_restore',a);glob=s[a:b];a=glob.index('/* Native arena helpers');b=glob.index('extern int dsh_argv_insert',a);glob=glob[:a]+glob[b:]
 if v==99:
  a=glob.index('typedef char dsh_glob_scratch_bound_v99');b=glob.index('/* The walker never',a);glob=glob[:a]+glob[b:]
 (w/('glob-%d.inc'%v)).write_text('#define dsh_run_block (dsh_transient_v43.run)\n#define dsh_path_record dsh_run_block\n'+find+glob)
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    for v in 98 99; do
        extra=; [ "$v" != 98 ] || extra=-DOLD_GLOB
        cp "$w/glob-$v.inc" "$w/glob-v99.inc"
        "$c" $flags $incs $extra -S "$base/daimos-dsh-glob-scratch-20261208-v99.c" -o "$w/$cc-$v.s"
        for emu in simh aap; do
            mode=go; [ "$emu" != aap ] || mode=step
            dir="$w/$cc-$v-$emu"
            p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 15000000 --start 1000 --timeout 120 --workdir "$dir" --name glob_scratch_v99 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$cc-$v.s" "$base/daimos-dsh-argv-native-20261208-v87.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
            echo "$cc V$v $emu PASS"
            if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/glob_scratch_v99.report.txt"; fi
        done
    done
done
