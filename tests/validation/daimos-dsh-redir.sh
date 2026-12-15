#!/bin/sh
# Real guest test using a source-matched kernel build and DSH fixture.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${EDCORE_PREBUILT_BUILD:?}" "${EDCORE_DSH_OVERRIDE:?}" "${EDCORE_DSH_BUNDLE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH=$PDP10_PREFIX/bin:$PATH
mkdir -p "$TMPDIR"
# Both suites use the same executable witness and guest setup.
case ${1:-redir} in
    redir|cursor) suite=${1:-redir} ;;
    *) echo "usage: $0 [redir|cursor]" >&2; exit 2 ;;
esac
w=$(mktemp -d "$TMPDIR/dsh-$suite.XXXXXX")
echo "Redirect witness evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
cc=$PDP10_PREFIX/bin/pdp10-dec-none-gcc
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-redir.c" -o "$w/test.s"
das -C -F -O "$w/test.dobj" "$w/test.s"
for part in crt0 syscall gcc_startup; do das -C -F -O "$w/$part.dobj" "$DAIMOS_REPO/userland/libc/$part.s"; done
"$cc" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$DAIMOS_REPO/userland/libc/u.c" -o "$w/u.s"
das -C -F -O "$w/u.dobj" "$w/u.s"
das -C -F -O "$w/uint-s6.dobj" "$DAIMOS_REPO/userland/libc/uint-s6.s"
das -C -F -O "$w/s6_uint.dobj" "$DAIMOS_REPO/userland/libc/s6_uint.s"
libgcc=$("$cc" -march=pdp6 -mcpu=pdp6 -print-libgcc-file-name)
dlink -b 020 -o "$w/test.dxr" -M "$w/test.map" "$w/crt0.dobj" "$w/syscall.dobj" "$w/gcc_startup.dobj" "$w/u.dobj" "$w/uint-s6.dobj" "$w/s6_uint.dobj" "$w/test.dobj" "$libgcc"
cp "$base/../../probes/daimos-dsh-$suite.txt" "$w/probes"
export DSH_PROFILE=minimal EDCORE_EXTRA_PROBES=$w/probes
export D6FS_EXTRA_ARGS="-f /CONFIG/V137W:$w/test.dxr:555:dxr"
sh "$base/daimos-edcore-dsh-live-20261206-v4.sh" "${CATCH_KERNEL_COMPILER:-gcc}" off 96
