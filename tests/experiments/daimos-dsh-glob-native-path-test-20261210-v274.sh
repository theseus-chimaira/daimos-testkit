#!/bin/sh
# V233 finite VFS fixture, rebound to the current native helper modules.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=${DSH_TEST_BASE:-$(CDPATH= cd -- "$(dirname "$0")" && pwd)}
w=$(mktemp -d "$TMPDIR/dsh-glob-lifetime-test-v263.XXXXXX")
echo "V263 native fixture: $w"
d=$DAIMOS_REPO/userland/dsh
lib=$DAIMOS_REPO/userland/libc
python3 - "$d" "$lib" "$w" <<'PY'
from pathlib import Path
import sys
d,lib,w=map(Path,sys.argv[1:]);s=(d/'dsh_exec.c').read_text()
a=s.index('static const kword_t dsh_const_v255_3[]');b=s.index('\n',a);t=s[a:b]+'\n'
a=s.index('#define DSH_FD_BROKEN');b=s.index('static int\ndsh_fd_dup(',a);t+=s[a:b]
a=s.index('static unsigned int\ndsh_alias_find(');b=s.index('static void\ndsh_alias_store_v213(',a);t+=s[a:b]
a=s.index('static int\ndsh_wild_match(');b=s.index('/* -1 means unchanged',a);t+=s[a:b]
s=(d/'dsh_s6.c').read_text();a=s.index('/* Both fixed strings and packed alias records');b=s.index('int\ndsh_find_equal_v232',a);t+=s[a:b]
s=(lib/'u.c').read_text();a=s.index('int\nu_s6_from_dirent(');b=s.index('\n}',a)+2;t+=s[a:b]
(w/'glob-v233.inc').write_text('#include "dsh_parse.h"\n'+t+'\n')
PY
incs="-I$w -I$d -I$lib -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_ARGV_V204 -DDSH_NATIVE_RUN_V202 $incs -S "$base/daimos-dsh-glob-prefix-test-20261209-v233.c" -o "$w/test.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --start 1000 --timeout 120 --workdir "$w/simh" --name glob_lifetime_v263 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/test.s" "$d/dsh_argv_pdp6_v87.s" "$d/dsh_s6_pdp6_v20.s" "$lib/s6_slice-v1.s" > "$w/simh.log" 2>&1 || { tail -30 "$w/simh.log"; exit 1; }
echo 'V263 SIMH: recursive glob/alias order, quoting, missing leaf, FD/heap cleanup PASS'
