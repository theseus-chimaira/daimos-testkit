#!/bin/sh
# Reuse V228/V202 packet, admission, allocation and refusal fixtures.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")/../host" && pwd)}
w=$(mktemp -d "$TMPDIR/dsh-scratch-host-v262.XXXXXX")
echo "V262 host evidence: $w"
src=$DAIMOS_REPO/userland/dsh
incs="-I$src -I$base -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
# V256's range API borrows packed payload, not the fixed S6 wrapper.
sed 's/dsh_make_path(\&out,\&a,/dsh_make_path(\&out,a.words,/g' "$base/daimos-dsh-run-packed-20261209-v202.c" > "$w/daimos-dsh-run-packed-20261209-v202.c"
# V256 removed the private text-to-S6 helper. The fixture constructs
# its own inputs using the existing public append primitive.
python3 - "$base/daimos-dsh-profile-20261209-v228.c" "$w/daimos-dsh-profile-20261209-v228.c" <<'PY_FIXTURE'
import sys
from pathlib import Path
p,q=map(Path,sys.argv[1:]);s=p.read_text();old='#include "dsh_exec.c"';assert s.count(old)==1
s=s.replace(old,old+"""
static int dsh_s6_from_text(struct dsh_s6 *s,const char *p)
{
        dsh_s6_clear(s);
        while(*p) if(dsh_s6_append(s,*p++)) return -1;
        return 0;
}
""",1);q.write_text(s)
PY_FIXTURE
for f in daimos-dsh-profile-20261209-v228 daimos-dsh-run-packed-20261209-v202; do
    fixture="$w/$f.c"
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_MINIMAL_PROFILE=1 -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_COMPLETION=0 "$fixture" "$src/dsh_s6.c" "$src/dsh_s6_text_v257.c" "$src/dsh_s6_copy_v257.c" "$src/dsh_interactive.c" -o "$w/$f"
    "$w/$f"
done
