#!/bin/sh
# V298 native leaves: reuse V90 mock stream and V78 DP oracle.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-native-leaves-v298.XXXXXX")
echo "V298 evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/libc
d=$DAIMOS_REPO/userland/dsh
incs="-I$lib -I$d -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'
"$cc" $flags $incs -S "$base/daimos-text-packed-20261210-v298.c" -o "$w/text-test.s"
"$cc" $flags $incs -DU_LIBC_PACKED_ONLY -S "$lib/text.c" -o "$w/text-ref.s"
python3 - "$d/dsh_exec.c" "$w/wild-ref.c" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
a=s.index('static int\ndsh_wild_match(')
b=s.index('\n}\n',a)+3
ref=s[a:b].replace('dsh_wild_match(', 'wild_ref_v298(',1)
Path(sys.argv[2]).write_text('#include "dsh.h"\n'+ref+'''
int old_match(const struct dsh_s6 *v,const struct dsh_s6 *p,const struct dsh_mask *m)
{
        return wild_ref_v298(v,p,m,0,(int)p->len);
}
''')
PY
"$cc" $flags $incs -S "$w/wild-ref.c" -o "$w/wild-ref.s"
"$cc" $flags $incs -Dnew_match=dsh_wild_match_v298 -S "$base/../experiments/daimos-dsh-glob-range-test-20261207-v78.c" -o "$w/wild-test.s"
for emu in simh aap; do
    for v in c asm; do
        impl=$lib/text_packed_pdp6_v298.s
        [ "$v" != c ] || impl=$w/text-ref.s
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/text-$v-$emu" --name text_v298 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/text-test.s" "$impl" > "$w/text-$v-$emu.log" 2>&1 || { tail -30 "$w/text-$v-$emu.log"; exit 1; }
        echo "text $v $emu: V90 + counted wrapper PASS"
    done
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/wild-$emu" --name wild_v298 --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/wild-test.s" "$w/wild-ref.s" "$d/dsh_wild_pdp6_v298.s" "$d/dsh_s6_pdp6_v20.s" > "$w/wild-$emu.log" 2>&1 || { tail -30 "$w/wild-$emu.log"; exit 1; }
    echo "wild $emu: 548 DP comparisons PASS"
done
