#!/bin/sh
# Real guest test using a source-matched kernel build and DSH fixture.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}" "${EDCORE_DSH_BUNDLE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/proc-catch-v130.XXXXXX")
echo "Caught-event evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-proc-catch-20261208-v130.c" -o "$w/test.s"
das -C -F -O "$w/test.dobj" "$w/test.s"
for part in crt0 syscall gcc_startup; do das -C -F -O "$w/$part.dobj" "$DAIMOS_REPO/userland/libc/$part.s"; done
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$DAIMOS_REPO/userland/libc/u.c" -o "$w/u.s"
das -C -F -O "$w/u.dobj" "$w/u.s"
das -C -F -O "$w/uint-s6.dobj" "$DAIMOS_REPO/userland/libc/uint-s6-v1.s"
das -C -F -O "$w/s6_uint.dobj" "$DAIMOS_REPO/userland/libc/s6_uint-v1.s"
libgcc=$("$cc" -march=pdp6 -mcpu=pdp6 -print-libgcc-file-name)
dlink -b 020 -o "$w/test.dxr" -M "$w/test.map" "$w/crt0.dobj" "$w/syscall.dobj" "$w/gcc_startup.dobj" "$w/u.dobj" "$w/uint-s6.dobj" "$w/s6_uint.dobj" "$w/test.dobj" "$libgcc"
cat > "$w/probes" <<'EOF'
probe event-catch-native
command /CONFIG/EVV130; ECHO RC:$?
line ^EV130 PASS MASK WAIT PIPE EXEC GROUP STOP CONT SLEEP$
line ^RC:0$
not_contains EV130 FAIL
end
EOF
# The raw input byte is queued after the command's CR; the child owns the
# foreground and receives it through the real native TTY read. The harness
# appends a final CR, which the child drains before restoring the mode.
{
    printf 'probe event-catch-tty\ncommand /CONFIG/EVV130 TTY\r\003\n'
    printf 'line ^EV130 PASS TTY INT$\nnot_contains EV130 FAIL\nend\n'
} >> "$w/probes"
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES=$w/probes
export D6FS_EXTRA_ARGS="-f /CONFIG/EVV130:$w/test.dxr:555:dxr"
sh "$base/daimos-edcore-dsh-live-20261206-v4.sh" "${CATCH_KERNEL_COMPILER:-gcc}" off 96
