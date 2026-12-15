#!/bin/sh
# Validate KPARSE's fatal malformed-token-stream handling on a full guest.
# KCC_BOOT_BUILD selects an explicitly staged candidate, never the host install.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${KCC_BOOT_BUILD:?select the candidate bootstrap directory}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-kpt-fatal.XXXXXX")
echo "Evidence: $work"
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
sha256sum "$KCC_BOOT_BUILD"/*.dxr > "$work/bootstrap.sha256"
printf '%s\n' 'int main(void) { return 0; }' > "$work/valid.c"
csix -e "$work/valid.c" "$work/valid.s6rec"
# Native binary streams contain four 9-bit octets per 36-bit word.
python3 - "$work" <<'PY'
import struct
import sys
from pathlib import Path

root = Path(sys.argv[1])
cases = {
    'BADMAGIC': b'BAD!',
    'BADEOF': b'KPTB',
    'BADTAG': b'KPTB\x00\x00\x00\x00',
    'BADLOC': b'KPTB\xff\x00\x00\x00',
    'BADREC': b'KPTB\x04\x00\x08A',
}
for name, data in cases.items():
    data += bytes(-len(data) % 4)
    with (root / (name + '.words')).open('wb') as out:
        for i in range(0, len(data), 4):
            word = 0
            for byte in data[i:i+4]:
                word = (word << 9) | byte
            out.write(struct.pack('<Q', word))
PY
args="-f /CONFIG/KPT-VALID.C:$work/valid.s6rec:644:binwords"
for name in BADMAGIC BADEOF BADTAG BADLOC BADREC; do
    args="$args -f /CONFIG/$name.KPT:$work/$name.words:644:binwords"
done
if [ -n "${KCC_TRUNCATED_KPT:-}" ]; then
    test -s "$KCC_TRUNCATED_KPT"
    args="$args -f /CONFIG/TRUNCATED.KPT:$KCC_TRUNCATED_KPT:644:binwords"
fi
DCS_PORT=${DCS_PORT:-32991}
GE_PORT=${GE_PORT:-46991}
for tool in pty-run tcp-run; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
        -o "$work/$tool" "$repo/tools/$tool.c"
done
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BUILD_ROOT="$work/system" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    KCC_BOOT_BUILD="$KCC_BOOT_BUILD" D6FS_EXTRA_ARGS="$args" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless.ini" "$DCS_PORT" "$GE_PORT"
cat > "$work/probes" <<'PROBES'
probe valid-kpt
command KCC -KPT -R=/CONFIG/VALID.KPT /CONFIG/KPT-VALID.C; ECHO STATUS:$?
line ^STATUS:0$
timeout 120
end
probe valid-kir
command /OPTION/BASE/LIBEXEC/KCC/KPARSE -R=/CONFIG/VALID.KIR /CONFIG/VALID.KPT; ECHO STATUS:$?
line ^STATUS:0$
timeout 120
end
PROBES
for name in BADMAGIC BADEOF BADTAG BADLOC BADREC; do
    cat >> "$work/probes" <<EOF
probe fatal-$name
command /OPTION/BASE/LIBEXEC/KCC/KPARSE -R=/CONFIG/$name.KIR /CONFIG/$name.KPT; ECHO STATUS:\$?
line ^STATUS:1$
contains Fatal error:
timeout 120
end
EOF
done
if [ -n "${KCC_TRUNCATED_KPT:-}" ]; then
    cat >> "$work/probes" <<'PROBES'
probe fatal-truncated-selfhost
command /OPTION/BASE/LIBEXEC/KCC/KPARSE -R=/CONFIG/TRUNCATED.KIR /CONFIG/TRUNCATED.KPT; ECHO STATUS:$?
line ^STATUS:1$
contains Fatal error:
timeout 600
end
PROBES
fi
cat >> "$work/probes" <<'PROBES'
probe orderly-halt
command HALT
terminal eof
end
PROBES
python3 "$repo/tests/validation/daimos-native-kcc-probe-limits.py" "$DAIMOS_REPO" "$work/probes"
"$repo/tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/headless.ini" \
    --pty-run "$work/pty-run" --tcp-run "$work/tcp-run" \
    --dcs-port "$DCS_PORT" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$work/boot/disk" > "$work/postflight.log"
echo 'daimos-native-kcc-kpt-fatal: PASS'
