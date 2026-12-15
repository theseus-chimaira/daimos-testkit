#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-wildcard.XXXXXX")
echo "Wildcard oracle evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$DAIMOS_REPO/userland/dsh/dsh_exec.c" "$w" <<'PY'
from pathlib import Path
import sys
src,work=map(Path,sys.argv[1:])
s=src.read_text()
a=s.index('static int\ndsh_wild_match(')
b=s.index('\n}\n',a)+3
t=s[a:b].replace('static int\n','int\n',1)
t=t.replace('dsh_wild_match(','tested_match(',1)
(work/'matcher.c').write_text('#include "dsh.h"\n#include "dsh_parse.h"\n'+t)
PY
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
src="$base/daimos-dsh-wildcard.c"
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -DHOST_TEST -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$src" "$w/matcher.c" "$s6_test_source" -o "$w/host"
"$w/host"
for compiler in gcc kcc; do
    case "$compiler" in
        gcc) cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6';;
        kcc) cc=$PDP10_PREFIX/bin/kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas';;
    esac
    for source in "$src" "$w/matcher.c"; do
        "$cc" $flags $incs -S "$source" -o "$w/$compiler-$(basename "$source" .c).s"
    done
    for emu in simh aap; do
        mode=go; [ "$emu" != aap ] || mode=step
        name=$compiler-$emu
        steps=15000000
        timeout=120
        if [ "$name" = kcc-aap ]; then
            # KCC's software byte-pointer adjustment in the independent
            # DP oracle is expensive. SIMH stepping reaches the same PCs
            # as AAP at 15M and 30M, and completes within 50M steps.
            steps=50000000
            timeout=360
        fi
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode "$mode" --step-limit "$steps" --timeout "$timeout" --workdir "$w/$name" --name wildcard --expect __test_exit=0 "$base/daimos-test-crt0.s" "$w/$compiler-"*.s "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6.s" > "$w/$name.log" 2>&1 || { tail -30 "$w/$name.log"; exit 1; }
        echo "$name: 612 comparisons PASS"
    done
done
