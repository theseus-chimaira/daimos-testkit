#!/bin/sh
# V298B uses the existing V90 reader and independent V78 range oracle.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-native-text-wild-v298b.XXXXXX")
echo "V298B evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/libc
d=$DAIMOS_REPO/userland/dsh
gcc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
incs="-I$lib -I$d -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
# Baseline V297 exact source, not a reconstruction of the old matcher.
git -C "$DAIMOS_REPO" show 1ec68c422aeb40a5bd4a53878ebd000c87d8f3a7:userland/dsh/dsh_exec.c > "$w/base.c"
python3 - "$w" "$d/dsh_exec.c" <<'PY'
from pathlib import Path
import sys
out=Path(sys.argv[1])
for src,name in [(out/'base.c','old'),(Path(sys.argv[2]),'new')]:
    s=src.read_text()
    a=s.index('static int\ndsh_wild_match(')
    b=s.index('#define DSH_ARGV_LOCAL_WORDS',a)
    t=s[a:b].replace('static int\n','int\n',1).replace('dsh_wild_match(',('old_range_v298b' if name=='old' else 'new_match')+'(',1)
    if name=='old':
        t+='int old_match(const struct dsh_s6 *v,const struct dsh_s6 *p,const struct dsh_mask *m) { return old_range_v298b(v,p,m,0,(int)p->len); }\n'
    (out/(name+'.c')).write_text('#include "dsh.h"\n#include "dsh_parse.h"\n'+t)
PY
src=$base/../experiments/daimos-dsh-glob-range-test-20261207-v78.c
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -DHOST_TEST -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$src" "$w/old.c" "$w/new.c" "$d/dsh_s6.c" -o "$w/host"
"$w/host"
for f in "$src" "$w/old.c" "$w/new.c" "$base/daimos-text-shared-read-20261208-v90.c"; do
    "$gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$f" -o "$w/$(basename "$f" .c).s"
done
"$gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DU_LIBC_PACKED_ONLY $incs -S "$lib/text.c" -o "$w/text-ref.s"
for emu in simh aap; do
    p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/wild-$emu" --name glob_oracle_v298b --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/daimos-dsh-glob-range-test-20261207-v78.s" "$w/old.s" "$w/new.s" "$d/dsh_s6_pdp6_v20.s" > "$w/wild-$emu.log" 2>&1 || { tail -30 "$w/wild-$emu.log"; exit 1; }
    echo "$emu V78 548 oracle comparisons PASS"
    for variant in c asm; do
        impl=$lib/text_packed_pdp6_v298b.s
        [ "$variant" != c ] || impl=$w/text-ref.s
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step --step-limit 15000000 --timeout 120 --workdir "$w/text-$variant-$emu" --name text_v298b --expect __test_exit=0 "$base/daimos-test-crt0-v1.s" "$w/daimos-text-shared-read-20261208-v90.s" "$impl" > "$w/text-$variant-$emu.log" 2>&1 || { tail -30 "$w/text-$variant-$emu.log"; exit 1; }
        echo "$emu V90 $variant PASS"
    done
done
