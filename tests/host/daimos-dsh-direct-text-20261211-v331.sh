#!/bin/sh
# Reuse the V18 length/short-read/error fixture for the existing FD API.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_DIRECT_READER:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
w=$(mktemp -d "$TMPDIR/dsh-direct-text-v331.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$base/daimos-dsh-packed-text-20261206-v18.c" "$w/test.c" <<'PY'
from pathlib import Path
import sys
a,b=map(Path,sys.argv[1:]);s=a.read_text()
s=s.replace('        struct u_text_reader r;\n','')
s=s.replace('                if (u_text_open_fd(&r,3)) return 1;\n','')
s=s.replace('u_text_getpacked(&r,','u_text_getpacked_fd(3,')
s=s.replace('u_text_open_fd(&r,3) || ','')
s=s.replace('u_text_gets6(&r,counted,31U)!=','u_text_getpacked_fd(3,counted+1,30U)!=')
s=s.replace(' || counted[0]!=n','')
s=s.replace('                u_text_close(&r);\n','')
s=s.replace('u_text_getpacked(0,buf,30U)','u_text_getpacked_fd(-1,buf,30U)')
s=s.replace('u_text_gets6(&r,buf,1)','u_text_getpacked_fd(3,0,1)')
b.write_text(s)
PY
incs="-I$DAIMOS_REPO/userland/libc"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
for mode in reference direct; do
    case "$mode" in
      reference) src="$DAIMOS_REPO/userland/libc/text.c";;
      direct) src="$DSH_DIRECT_READER";;
    esac
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror -DU_LIBC_PACKED_ONLY $incs -I"$PDP10_PREFIX/include" "$w/test.c" "$src" -o "$w/$mode"
    "$w/$mode"
done
echo "V331 direct decoder V18 reference/candidate PASS ($w)"
