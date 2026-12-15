#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
DSH_GCC=${DSH_GCC:-$PDP10_PREFIX/bin/pdp10-dec-none-gcc}
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-alias.XXXXXX")
echo "Production alias evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" "$DAIMOS_REPO" <<'PY2'
from pathlib import Path
import sys
w,repo=map(Path,sys.argv[1:])
s=(repo/'userland/dsh/dsh_exec.c').read_text()
lib=(repo/'userland/dsh/dsh_s6.c').read_text()
def function(source, signature):
    a=source.index(signature)
    b=source.index('\n}\n',a)+3
    return source[a:b]
# Extract the exact existing production functions, not a reconstruction
# of the alias cases. The native record and slice leaves are linked below.
parts=[function(lib,'int\ndsh_copy_range('),
       function(lib,'int\ndsh_find_equal('),
       function(lib,'int\ndsh_split_assignment('),
       function(s,'static unsigned int\ndsh_alias_find('),
       function(s,'static const kword_t *\ndsh_alias_value('),
       function(s,'static void\ndsh_alias_store(')]
a=s.index('enum dsh_builtin_id {')
b=s.index('\n};',a)+3
parts.extend([s[a:b],function(s,'static int\ndsh_builtin_variables(')])
(w/'alias-implementation.inc').write_text('\n\n'.join(parts)+'\n')
PY2
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for compiler in gcc kcc; do
    case "$compiler" in
        gcc) cc=$DSH_GCC; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6';;
        kcc) cc=$PDP10_PREFIX/bin/kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas';;
    esac
    for emu in simh aap; do
        extra=; [ "$emu" != aap ] || extra=-DALIAS_CURATED
        name=$compiler-$emu
        "$cc" $flags $incs $extra -S "$base/daimos-dsh-alias.c" -o "$w/$name.s"
        mode=go; [ "$emu" != aap ] || mode=step
        dir="$w/$name"
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit 150000000 --start 1000 --timeout 120 --workdir "$dir" --name alias --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$name.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" "$DAIMOS_REPO/userland/libc/put-s6.s" "$DAIMOS_REPO/userland/libc/s6_slice.s" "$DAIMOS_REPO/userland/libc/s6_find.s" > "$dir.log" 2>&1 || { tail -30 "$dir.log"; exit 1; }
        echo "Production alias $name PASS"
        if [ "$emu" = aap ]; then grep '^P10RUN_STOP_V1' "$dir/alias.report.txt"; fi
    done
done
