#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-semantic-host-v193.XXXXXXXX")
echo "Semantic host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libhelp";ds="$DAIMOS_REPO/userland/dsh"
incs="-I$ds -I$DAIMOS_REPO/userland/libc -I$lib -I$w -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
cc=${HOST_CC:-cc}
"$cc" -std=c99 -O2 -Wall -Wextra -Werror -I"$lib" "$DAIMOS_REPO/tools/host/sixmd-check.c" "$lib/sixmd-desc-v189.c" -o "$w/check"
cat > "$w/USERDEMO.SIXMD" <<'PAGE'
%SIXMD 1
# @?USERDEMO - USER TEST
## @?OPTIONS
NONE.
## @?OPERANDS
### @?USER
PAGE
"$w/check" --bundle-v192 "$DAIMOS_REPO/userland/manual/"*.SIXMD "$w/USERDEMO.SIXMD" > "$w/COMPLETE.V193.bin"
python3 - "$w" <<'PY'
import sys
from pathlib import Path
w=Path(sys.argv[1]);data=(w/'COMPLETE.V193.bin').read_bytes();words=[int.from_bytes(data[i:i+8],'little') for i in range(0,len(data),8)]
(w/'sixmd-bundle-corpus-v193.h').write_text('#define BUNDLE_WORDS_V193 %dU\nstatic const kword_t bundle_v193[] = {\n'%len(words)+',\n'.join('    '+', '.join('0%oUL'%x for x in words[i:i+6]) for i in range(0,len(words),6))+'\n};\n')
PY
"$cc" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_ENABLE_COMPLETION=1 -DU_LIBC_PACKED_ONLY "$base/daimos-dsh-semantic-20261209-v193.c" "$ds/dsh_complete_v44.c" "$ds/dsh_semantic_v193.c" "$ds/dsh_exec.c" "$ds/dsh_s6.c" "$ds/dsh_s6_text_v257.c" "$ds/dsh_s6_copy_v257.c" "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/libc/u.c" "$lib/sixmd-desc-v189.c" "$lib/sixmd-bundle-v192.c" -o "$w/test"
"$w/test"
"$cc" -std=c99 -O2 $incs -DDSH_ENABLE_COMPLETION=0 -c "$ds/dsh_semantic_v193.c" -o "$w/disabled.o"
test -z "$(nm "$w/disabled.o")"
