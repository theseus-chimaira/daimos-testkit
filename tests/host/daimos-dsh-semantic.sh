#!/bin/sh
set -eu
s6_test_source=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)/dsh_s6_test.c
native_ref=$(CDPATH= cd -- "$(dirname "$0")/../fixtures/native-c-reference" && pwd)
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-semantic-host.XXXXXXXX")
echo "Semantic host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib="$DAIMOS_REPO/userland/libhelp"; shared="${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}";ds="$DAIMOS_REPO/userland/dsh"
incs="-I$ds -I$DAIMOS_REPO/userland/libc -I$lib -I$shared -I$w -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"; done
cc=${HOST_CC:-cc}
"$cc" -std=c99 -O2 -Wall -Wextra -Werror -I"$shared" "${PDP10_TOOLS_REPO:-$DAIMOS_REPO/../daimos-tools}/sixmd-check.c" "$shared/sixmd-desc.c" -o "$w/check"
cat > "$w/USERDEMO.SIXMD" <<'PAGE'
%SIXMD 1
# @?USERDEMO - USER TEST
## @?OPTIONS
NONE.
## @?OPERANDS
### @?USER
PAGE
"$w/check" --bundle "$DAIMOS_REPO/userland/manual/"*.SIXMD "$w/USERDEMO.SIXMD" > "$w/COMPLETE.bin"
python3 - "$w" <<'PY'
import sys
from pathlib import Path
w=Path(sys.argv[1]);data=(w/'COMPLETE.bin').read_bytes();words=[int.from_bytes(data[i:i+8],'little') for i in range(0,len(data),8)]
(w/'sixmd-bundle-corpus.h').write_text('#define BUNDLE_WORDS %dU\nstatic const kword_t bundle[] = {\n'%len(words)+',\n'.join('    '+', '.join('0%oUL'%x for x in words[i:i+6]) for i in range(0,len(words),6))+'\n};\n')
PY
"$cc" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs -DDSH_ENABLE_COMPLETION=1 -DU_LIBC_PACKED_ONLY "$base/daimos-dsh-semantic.c" "$base/../lib/host-s6.c" "$ds/dsh_complete.c" "$ds/dsh_semantic.c" "$ds/dsh_lex.c" "$ds/dsh_exec.c" "$s6_test_source" "$ds/dsh_s6_text.c" "$native_ref/dsh_s6_copy.c" "$DAIMOS_REPO/userland/libc/text.c" "$DAIMOS_REPO/userland/libc/u.c" "$shared/sixmd-desc.c" "$lib/sixmd-bundle.c" -o "$w/test"
"$w/test"
"$cc" -std=c99 -O2 $incs -DDSH_ENABLE_COMPLETION=0 -c "$ds/dsh_semantic.c" -o "$w/disabled.o"
test -z "$(nm "$w/disabled.o")"
