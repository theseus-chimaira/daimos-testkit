#!/bin/sh
# Run the source-linked supervisor regression in both INIT profiles.
set -eu
: "${DAIMOS_REPO:?set DAIMOS_REPO}"
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/init-supervisor-v20261211-1.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
generator="$DAIMOS_REPO/userland/init/inittab-header-v20261211-4.py"
cat > "$work/inittab" <<'EOF'
# Two services sharing one immutable path.
0:RESPWN:/SYSTEM/EXEC/LOGIN
1:ONCE:/SYSTEM/EXEC/LOGIN:NATIVE
EOF
python3 "$generator" "$work/inittab" "$work/inittab-generated-v20261211-4.h"
# Invalid build input must fail without replacing an existing valid header.
cp "$work/inittab-generated-v20261211-4.h" "$work/expected.h"
for invalid in '0:RESPAWN:/X' '21:RESPWN:/X' '0:RESPWN:' '0:RESPWN:/X:BAD' '# EMPTY'; do
        printf '%s\n' "$invalid" > "$work/invalid"
        if python3 "$generator" "$work/invalid" "$work/inittab-generated-v20261211-4.h" 2>"$work/error"; then
                echo "generator accepted invalid record: $invalid" >&2
                exit 1
        fi
        cmp "$work/expected.h" "$work/inittab-generated-v20261211-4.h"
done
for profile in full minimal; do
        flags=-DU_LIBC_CONFIG_V20261211_1
        if [ "$profile" = minimal ]; then
                flags="$flags -Dminimal -DU_LIBC_FIELDS_ONLY_V20261211_1"
        fi
        "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
            -ffunction-sections -fdata-sections -Wl,--gc-sections $flags \
            -I"$work" -I"$DAIMOS_REPO/userland/init" -I"$DAIMOS_REPO/userland/libc" \
            -I"$DAIMOS_REPO/system/kernel/proc" \
            -I"$DAIMOS_REPO/system/kernel/core" \
            -I"$DAIMOS_REPO/system/kernel/fs" \
            -I"$DAIMOS_REPO/system/kernel/storage" -I"$PDP10_PREFIX/include" \
            "$self/daimos-init-supervisor-v20261211-1.c" \
            "$DAIMOS_REPO/userland/libc/u.c" \
            "$DAIMOS_REPO/userland/libc/config_s6_v20261211_3.c" \
            "$DAIMOS_REPO/userland/libc/text_direct_v331.c" -o "$work/$profile"
        printf '%s: ' "$profile"
        "$work/$profile"
done
