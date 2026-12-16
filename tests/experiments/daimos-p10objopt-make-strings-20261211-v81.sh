#!/bin/sh
# Test existing and experimental MAKE compiled functions, not a full MAKE run.
set -eu
: "${PDP10_PREFIX:?}" "${V81_WORK:?}" "${DAIMOS_REPO:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
lib=$DAIMOS_REPO/userland/libc
w=$V81_WORK/make-string-tests
mkdir "$w"
"$PDP10_PREFIX/bin/pdp10-dec-none-gcc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -S "$base/daimos-p10objopt-make-strings-20261211-v81.c" -o "$w/test.s"
for v in reference candidate; do
    case $v in
      reference) src=$V81_WORK/build/userland/make/exec/make.s;;
      candidate) src=$V81_WORK/alternatives/make-reuse-v81.s;;
    esac
    python3 - "$src" "$w/$v.s" <<'PY'
import sys,pathlib,re
s=pathlib.Path(sys.argv[1]).read_text()
m=re.search(r'(?ms)^make_strlen:\n.*?(?=^make_append:)',s)
assert m and m[0].count('make_streq:')==1
pathlib.Path(sys.argv[2]).write_text('.text\n.globl make_strlen,make_streq\n'+m[0])
PY
    for cpu in pdp6 ka10; do
      "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step --start 1000 --step-limit 15000000 --timeout 90 --workdir "$w/$v-$cpu" --name "make-strings-v81-$v-$cpu" --expect __test_exit=0 "$base/../validation/daimos-test-crt0.s" "$w/test.s" "$w/$v.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strlen.s" "$PDP10_PREFIX/lib/kcc/freestanding/kcc-libc-strcmp.s"
    done
done
