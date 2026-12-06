#!/bin/sh
# Real PDP-6/DCS acceptance for the packed line editor and shell policy.
# Usage: script gcc|kcc off|on [96|256]
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
[ "$#" -ge 2 ] && [ "$#" -le 3 ] || exit 2
compiler=$1
history=$2
memory=${3:-96}
case "$history" in
    on) history_flag=-DDSH_ENABLE_HISTORY=1 ;;
    off) history_flag=-DDSH_ENABLE_HISTORY=0 ;;
    *) exit 2 ;;
esac
# A mixed-toolchain diagnostic may install an already linked DSH instead
# of the shell built with this kernel. Never relax the normal image gate.
if [ -n "${EDCORE_DSH_OVERRIDE:-}" ]; then
    test -f "$EDCORE_DSH_OVERRIDE"
    export SYSTEM_DSH_DXR="$EDCORE_DSH_OVERRIDE"
    history_flag=-DDSH_ENABLE_HISTORY=0
    printf 'Diagnostic DSH override: %s\n' "$SYSTEM_DSH_DXR"
    sha256sum "$SYSTEM_DSH_DXR"
fi
case "$compiler" in
    gcc) flag_arg="GCCFLAGS=-std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $history_flag" ;;
    kcc) flag_arg="KCCFLAGS=-Pgnu99 -O -x=pdp6 -m=gas $history_flag" ;;
    *) exit 2 ;;
esac
case "$memory" in
    96) core=0300000 ;;
    256) core=01000000 ;;
    *) exit 2 ;;
esac
work=$(mktemp -d "$TMPDIR/edcore-dsh-live-v3-$compiler-$history.XXXXXX")
echo "EDCORE live diagnostics: $work"
build=$work/build
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
dcs_port=${EDCORE_DCS_PORT:-32914}
ge_port=${EDCORE_GE_PORT:-46914}
make -s -j "${EDCORE_BUILD_JOBS:-4}" \
    -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$build" BOOT_PROFILE=full ROOT=disk COMPILER="$compiler" \
    BOOT_CORE_WORDS="$core" SIMH_CPU_KWORDS="$memory" "$flag_arg" \
    > "$work/build.log" 2>&1 || { tail -45 "$work/build.log"; exit 1; }
echo 'Locally built DSH (not the override, if one is selected):'
dxrcheck "$build/userland-build/userland/dsh.dxr"
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$build/disk" > "$work/preflight.log" 2>&1
mkdir -p "$work/media"
cp -a "$build/disk" "$build/drum" "$work/media/"
"$base/../lib/daimos-simh-headless.sh" "$build/boot.ini" \
    "$work/headless.ini" "$dcs_port" "$ge_port"
sed -e "s|$build/disk/|$work/media/disk/|g" \
    -e "s|$build/drum/|$work/media/drum/|g" \
    "$work/headless.ini" > "$work/boot.ini"
for relay in pty tcp; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
        -o "$work/$relay" "$base/../../tools/$relay-run-v1.c"
done
{
    # Literal terminal control characters; assert the executed output line,
    # not merely the terminal's echo of the unexecuted command.
    printf 'probe cross-word-insert\ncommand echo edcore-abdefghijk\002\002\002\002\002\002\002\002c\n'
    printf 'line ^EDCORE-ABCDEFGHIJK$\nend\n'
    printf 'probe cross-word-delete\ncommand ECHO EDCORE-12X3456789\002\002\002\002\002\002\002\177\n'
    printf 'line ^EDCORE-123456789$\nend\n'
    printf 'probe cursor-right\ncommand ECHO EDCORE-ABD\002\002\006C\n'
    printf 'line ^EDCORE-ABCD$\nend\n'
    printf 'probe completion\ncommand ECH\t EDCORE-TAB\n'
    printf 'line ^EDCORE-TAB$\nend\n'
    if [ "$history" = on ]; then
        printf 'probe history-source\ncommand ECHO EDCORE-HIST-A\n'
        printf 'line ^EDCORE-HIST-A$\nend\n'
        printf 'probe history-edit\ncommand \020\177B\n'
        printf 'line ^EDCORE-HIST-B$\nend\n'
    fi
    cat <<'EOF'
probe external-true
command TRUE; ECHO STATUS:$?
line ^STATUS:0$
end
probe orderly-halt
command HALT
terminal eof
end
EOF
} > "$work/probes"
"$base/../../tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot.ini" \
    --pty-run "$work/pty" --tcp-run "$work/tcp" --dcs-port "$dcs_port" \
    --login ROOT --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md" --boot-timeout 120 --timeout 30 || {
        cat "$work/report.md" >&2 2>/dev/null || true
        exit 1
    }
"$PDP10_PREFIX/bin/d6fsck" -n 4 -d "$work/media/disk" \
    > "$work/postflight.log" 2>&1
echo "EDCORE DCS live v3: PASS ($compiler kernel, history $history, $memory K)"
