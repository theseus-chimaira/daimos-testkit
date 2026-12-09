#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-fds-host-v229.XXXXXX")
echo "FD host evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -ffunction-sections -fdata-sections -Wl,--gc-sections $incs "$base/daimos-dsh-fds-20261209-v229.c" -DDSH_MINIMAL_PROFILE=1 -DDSH_ENABLE_HISTORY=0 -DDSH_ENABLE_EDITOR=0 -DDSH_ENABLE_COMPLETION=0 "$DAIMOS_REPO/userland/dsh/dsh_s6.c" -o "$w/test"
"$w/test"
