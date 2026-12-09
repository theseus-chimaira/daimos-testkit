#!/bin/sh
# Reproduce the V92 native BG and device STOP checks on one matched kernel
# and shell. All writable root images and logs are versioned private copies.
# Usage: script gcc|kcc BUILD DSH_DXR DSH_BUNDLE|- SIMH DCS_BASE GE_BASE
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
[ "$#" -eq 7 ] || exit 2
compiler=$1
build=$2
shell=$3
bundle=$4
simh=$5
dcs=$6
ge=$7
case "$compiler" in gcc|kcc) ;; *) exit 2;; esac
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-job-controls-v220.XXXXXX")
echo "V92 job controls evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in core proc fs mm storage drivers modules; do
        incs="$incs -I$DAIMOS_REPO/system/kernel/$d"
done
for obj in crt0 syscall syscall_helpers; do
        das -C -F -O "$w/$obj.dobj" "$DAIMOS_REPO/userland/libc/$obj.s"
done
libgcc=$($DSH_GCC -print-libgcc-file-name)
for pair in 'bg92 daimos-dsh-bg-recency' 'stop9 daimos-dsh-device-stop'; do
        name=${pair%% *}
        source=${pair#* }
        "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs \
            -S "$base/$source-20261208-v92.c" -o "$w/$name.s"
        das -C -F -O "$w/$name.dobj" "$w/$name.s"
        dlink --daimos-uuo-relax -b 020 -o "$w/$name.dxr" \
            -M "$w/$name.map" "$w/crt0.dobj" "$w/syscall.dobj" \
            "$w/syscall_helpers.dobj" "$w/$name.dobj" "$libgcc"
done
export DSH_PROFILE=minimal SIMH_PDP6="$simh"
export EDCORE_PREBUILT_BUILD="$build" EDCORE_DSH_OVERRIDE="$shell"
if [ "$bundle" = - ]; then unset EDCORE_DSH_BUNDLE; else export EDCORE_DSH_BUNDLE="$bundle"; fi
unset EDCORE_EXTRA_PROBES EDCORE_DSH_INTERACTIVE_BUNDLE
export D6FS_EXTRA_ARGS="-f /SYSTEM/EXEC/BG92:$w/bg92.dxr:555:dxr -f /SYSTEM/EXEC/STOP9:$w/stop9.dxr:555:dxr"
EDCORE_DCS_PORT="$dcs" EDCORE_GE_PORT="$ge" \
        sh "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$compiler" off 96 \
        > "$w/pack.log" 2>&1 || { cat "$w/pack.log"; exit 1; }
cat "$w/pack.log"
source_run=$(sed -n 's/^EDCORE live diagnostics: //p' "$w/pack.log" | head -1)
for kind in bg-recency device-stop; do
        dcs=$((dcs+1)); ge=$((ge+1))
        script="$base/daimos-dsh-$kind-20261208-v92.py"
        if [ "$kind" = bg-recency ]; then
                script="$base/daimos-dsh-bg-recency-20261209-v220.py"
        fi
        python3 "$script" \
            "$source_run" "$simh" "$w/$kind" "$dcs" "$ge" \
            > "$w/$kind.log" 2>&1 || { cat "$w/$kind.log"; exit 1; }
        cat "$w/$kind.log"
done
