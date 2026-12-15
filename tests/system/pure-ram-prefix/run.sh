#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}"
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
src="$DAIMOS_REPO/system/kernel"
cc -D_GNU_SOURCE -DDAIMOS_TEST_HOST_WORD_ADDR \
    -DDAIMOS_SWAPLESS_PURE_RAM=1 \
    -DDAIMOS_SWAPLESS_PREFIX=1 \
    -std=c89 -O2 -Wall -Wextra -Werror -pedantic \
    -I"$src/proc" -I"$src/core" -I"$src/mm" -I"$src/fs" \
    -I"$src/storage" -I"$src/modules" -I"$src/drivers" \
    -I"${PDP10_PREFIX:-$HOME/cross}/include" \
    "$src/proc/proc_pure_ram.c" \
    "$src/proc/proc_pure_restore.c" \
    "$src/proc/proc_storage_map.c" \
    "$src/proc/proc_packed_layout.c" \
    "$src/proc/proc_packed_owner.c" \
    "$(dirname "$0")/test-prefix.c" \
    -o "$TMPDIR/pure-ram-prefix-host"
"$TMPDIR/pure-ram-prefix-host"
