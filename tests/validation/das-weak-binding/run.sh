#!/bin/sh
# Exercise the published six-overlay native DAS and resident DLINK.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${DAS_NATIVE_BUILD:?verified DAS/DOVL directory}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
repo=$(CDPATH= cd -- "$here/../../.." && pwd)
w=$(mktemp -d "$TMPDIR/das-weak-guest.XXXXXX")
echo "Evidence: $w"
for name in main provider; do
    das -C -O "$w/$name.dobj" "$here/$name.s"
done
dlink -b 020 -o "$w/missing.dxr" "$w/main.dobj"
dlink -b 020 -o "$w/strong.dxr" "$w/main.dobj" "$w/provider.dobj"
python3 - "$here" "$w" <<'PY'
from pathlib import Path
import struct
import sys
src, out = map(Path, sys.argv[1:])
for name in ('main', 'provider'):
    raw = (src / (name + '.s')).read_bytes()
    words = (sum(c << (29 - 7*i) for i, c in enumerate(raw[j:j+5]))
             for j in range(0, len(raw), 5))
    (out / (name + '.a7')).write_bytes(b''.join(struct.pack('<Q', v)
                                               for v in words))
PY
for tool in pty-run tcp-run; do
    cc -std=c99 -O2 -Wall -Wextra -Werror -o "$w/$tool" "$repo/tools/$tool.c"
done
build="$w/build"
make -s -j2 -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build" BUILD_ROOT="$w/system" BOOT_PROFILE=full ROOT=disk \
    DAIMOS_MACHINE=pdp6 BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    DAS_NATIVE_BUILD="$DAS_NATIVE_BUILD" \
    "D6FS_EXTRA_ARGS=-f /CONFIG/WEAK.S:$w/main.a7:444:binwords -f /CONFIG/STRONG.S:$w/provider.a7:444:binwords" \
    > "$w/build.log" 2>&1 || { tail -40 "$w/build.log"; exit 1; }
d6fsck -n 4 -d "$build/disk" > "$w/preflight.log"
dcs=${DCS_PORT:-32961}
ge=${GE_PORT:-46961}
sh "$repo/tests/lib/daimos-simh-headless.sh" "$build/boot.ini" "$w/boot.ini" "$dcs" "$ge"
cat > "$w/probes" <<'PROBES'
probe weak-object
command DAS -A -C -O /CONFIG/WEAK.DOBJ /CONFIG/WEAK.S; ECHO RC:$?
contains RC:0
end
probe strong-object
command DAS -A -C -O /CONFIG/STRONG.DOBJ /CONFIG/STRONG.S; ECHO RC:$?
contains RC:0
end
probe missing-provider
command DLINK -B 020 -O /CONFIG/MISSING.DXR /CONFIG/WEAK.DOBJ; ECHO RC:$?
contains RC:0
end
probe strong-provider
command DLINK -B 020 -O /CONFIG/STRONG.DXR /CONFIG/WEAK.DOBJ /CONFIG/STRONG.DOBJ; ECHO RC:$?
contains RC:0
end
probe orderly-halt
command HALT
terminal eof
end
PROBES
"$repo/tools/daimos-simh-harness.sh" --daimos-repo "$DAIMOS_REPO" \
    --dofile "$w/boot.ini" --pty-run "$w/pty-run" --tcp-run "$w/tcp-run" \
    --dcs-port "$dcs" --login ROOT --probes "$w/probes" \
    --work-dir "$w/run" --markdown-report "$w/report.md" --boot-timeout 120 --timeout 180
d6fsck -n 4 -d "$build/disk" > "$w/postflight.log"
cc -std=c99 -O2 -Wall -Wextra -Werror -I"$DAIMOS_REPO/../daimos-tools" \
    "$repo/tools/d6fs-extract-path.c" -o "$w/extract"
for pair in 'WEAK.DOBJ main.dobj' 'STRONG.DOBJ provider.dobj' \
            'MISSING.DXR missing.dxr' 'STRONG.DXR strong.dxr'; do
    set -- $pair
    "$w/extract" "$build/disk" "/CONFIG/$1" "$w/guest-$2"
    cmp "$w/$2" "$w/guest-$2"
done
echo 'PASS: native DAS weak symbols and DLINK, exact host-reference words'
