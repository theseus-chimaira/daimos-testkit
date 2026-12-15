#!/bin/sh
set -eu
retired=$(CDPATH= cd -- "$(dirname "$0")/../../fixtures/retired-daimos" && pwd)
: "${DAIMOS_REPO:?}"
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
src="$DAIMOS_REPO/system/kernel"
cc -I"$retired/system/kernel/proc" -D_GNU_SOURCE -DDAIMOS_TEST_HOST_WORD_ADDR \
    -DDAIMOS_SWAPLESS_PURE_RAM_V1379=1 \
    -std=c89 -O2 -Wall -Wextra -Werror -pedantic \
    -I"$src/proc" -I"$src/core" -I"$src/mm" -I"$src/fs" \
    -I"$src/storage" -I"$src/modules" -I"$src/drivers" \
    -I"${PDP10_PREFIX:-$HOME/cross}/include" \
    "$retired/system/kernel/proc/proc_pure_ram_registryfree.c" \
    "$src/proc/proc_storage_map.c" \
    "$src/proc/proc_packed_layout.c" \
    "$src/proc/proc_packed_owner.c" \
    "$(dirname "$0")/test-registryfree.c" \
    -o "$TMPDIR/pure-ram-registryfree-host"
"$TMPDIR/pure-ram-registryfree-host"
