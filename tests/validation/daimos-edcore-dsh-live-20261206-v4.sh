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
machine=${DAIMOS_MACHINE:-pdp6}
profile=full
case "$memory" in
    64) core=0200000; profile=lowmem; [ "$machine" = ka10 ] || exit 2 ;;
    96) core=0300000 ;;
    256) core=01000000 ;;
    *) exit 2 ;;
esac
work=$(mktemp -d "$TMPDIR/edcore-dsh-live-v4-$compiler-$history.XXXXXX")
echo "EDCORE live diagnostics: $work"
build=$work/build
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
dcs_port=${EDCORE_DCS_PORT:-32914}
ge_port=${EDCORE_GE_PORT:-46914}
if [ -n "${EDCORE_PREBUILT_BUILD:-}" ]; then
    # Diagnostic only: repack the proven kernel fixture with the GCC DSH.
    # No kernel or userspace recompilation; all writes use private media.
    : "${EDCORE_DSH_OVERRIDE:?prebuilt fixture requires explicit shell}"
    build=$EDCORE_PREBUILT_BUILD
    cat > "$work/repack-v4.mk" <<'MAKE'
.PHONY: edcore-repack-v4
edcore-repack-v4:
	$(MKDSK) -n 4 -m clean -p $(IMAGE_BOOT_WORDS) -o $(DISK_DIR) --d6fs-layout --logstore-blocks $(D6FS_LOGSTORE_BLOCKS) --swap-tail-blocks $(D6FS_SWAP_TAIL_BLOCKS) --spare-blocks $(D6FS_SPARE_BLOCKS) --member-sectors 0130000,0130000,0130000,0130000
	$(MKD6FS) -n 4 -d $(DISK_DIR) $(D6FS_ROOT_ARGS) $(if $(EDCORE_DSH_BUNDLE),-f "/SYSTEM/DSHOVL:$(EDCORE_DSH_BUNDLE):444:binwords") $(if $(EDCORE_DSH_INTERACTIVE_BUNDLE),-f "/SYSTEM/DSHINT:$(EDCORE_DSH_INTERACTIVE_BUNDLE):444:binwords")
	$(LOGSTORE) -n 4 -d $(DISK_DIR) --init
MAKE
    mkdir -p "$work/media"
    make -s -C "$DAIMOS_REPO/system/boot/pdp6" -f Makefile \
        -f "$work/repack-v4.mk" edcore-repack-v4 BUILD="$build" \
        DAIMOS_MACHINE="$machine" BOOT_PROFILE="$profile" ROOT=disk COMPILER="$compiler" \
        BOOT_CORE_WORDS="$core" SIMH_CPU_KWORDS="$memory" \
        DISK_DIR="$work/media/disk" SYSTEM_DSH_DXR="$EDCORE_DSH_OVERRIDE" \
        > "$work/build.log" 2>&1 || { tail -45 "$work/build.log"; exit 1; }
    if [ -d "$build/drum" ]; then cp -a "$build/drum" "$work/media/"; fi
else
    make -s -j "${EDCORE_BUILD_JOBS:-4}" \
        -C "$DAIMOS_REPO/system/boot/pdp6" image \
        BUILD="$build" DAIMOS_MACHINE="$machine" BOOT_PROFILE="$profile" ROOT=disk COMPILER="$compiler" \
        BOOT_CORE_WORDS="$core" SIMH_CPU_KWORDS="$memory" "$flag_arg" \
        > "$work/build.log" 2>&1 || { tail -45 "$work/build.log"; exit 1; }
    echo 'Locally built DSH (not the override, if one is selected):'
    dxrcheck "$build/userland-build/userland/dsh.dxr"
    mkdir -p "$work/media"
    cp -a "$build/disk" "$work/media/"
    if [ -d "$build/drum" ]; then cp -a "$build/drum" "$work/media/"; fi
fi
"${D6FSCK:-$PDP10_PREFIX/bin/d6fsck}" -n 4 -d "$work/media/disk" > "$work/preflight.log" 2>&1
cp -a "$build/media" "$work/extra-media"
"$base/../lib/daimos-simh-headless.sh" "$build/boot.ini" \
    "$work/headless.ini" "$dcs_port" "$ge_port"
sed -e "s|$build/disk/|$work/media/disk/|g" \
    -e "s|$build/drum/|$work/media/drum/|g" \
    -e "s|$build/media/|$work/extra-media/|g" \
    -e "s|$build/boot.simh.log|$work/boot.simh.log|g" \
    "$work/headless.ini" > "$work/boot.ini"
for relay in pty tcp; do
    "${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
        -o "$work/$relay" "$base/../../tools/$relay-run.c"
done
{
    # Literal terminal control characters; assert the executed output line,
    # not merely the terminal's echo of the unexecuted command.
    if [ "${DSH_PROFILE:-standard}" = minimal ]; then
        [ "$history" = off ] || exit 2
        printf 'probe basic-erase\ncommand echo EDCORE-ABX\177C\n'
        printf 'line ^EDCORE-ABC$\nend\n'
        printf 'probe tab-separator\ncommand ECHO\tEDCORE-TAB\n'
        printf 'line ^EDCORE-TAB$\nend\n'
    else
        printf 'probe cross-word-insert\ncommand echo edcore-abdefghijk\002\002\002\002\002\002\002\002c\n'
        printf 'line ^EDCORE-ABCDEFGHIJK$\nend\n'
        printf 'probe cross-word-delete\ncommand ECHO EDCORE-12X3456789\002\002\002\002\002\002\002\177\n'
        printf 'line ^EDCORE-123456789$\nend\n'
        printf 'probe cursor-right\ncommand ECHO EDCORE-ABD\002\002\006C\n'
        printf 'line ^EDCORE-ABCD$\nend\n'
        printf 'probe completion\ncommand ECH\t EDCORE-TAB\n'
        printf 'line ^EDCORE-TAB$\nend\n'
        printf 'probe vi-insert\ncommand ECHO EDCORE-ABD\033hiC\n'
        printf 'line ^EDCORE-ACBD$\nend\n'
        printf 'probe vi-word-delete\ncommand ECHO EDCORE-VI XOK\033bx\n'
        printf 'line ^EDCORE-VI OK$\nend\n'
        printf 'probe vi-append\ncommand ECHO EDCORE-VI\033A-APPEND\n'
        printf 'line ^EDCORE-VI-APPEND$\nend\n'
    fi
    if [ "$history" = on ]; then
        printf 'probe history-source\ncommand ECHO EDCORE-HIST-A\n'
        printf 'line ^EDCORE-HIST-A$\nend\n'
        printf 'probe history-edit\ncommand \020\177B\n'
        printf 'line ^EDCORE-HIST-B$\nend\n'
    fi
    if [ -n "${EDCORE_EXTRA_PROBES:-}" ]; then
        cat "$EDCORE_EXTRA_PROBES"
    fi
    if [ "${DSH_PROFILE:-standard}" != minimal ]; then
        printf '%s\n' 'probe regsix-substitution'
        printf '%s\n' "command REGEX -S '\\(AB\\)' XABAB '&-\\1'"
        printf '%s\n' 'line ^XAB-ABAB$' end
        printf '%s\n' 'probe regsix-ere'
        printf '%s\n' "command IF REGEX -E 'A+B' AAAB THEN ECHO REGEX-ERE FI"
        printf '%s\n' 'line ^REGEX-ERE$' end
        # Real descriptor-driven completion, including an option operand.
        printf '%s\n' 'probe semantic-create'
        printf '%s\n' 'command ECHO SEMANTIC-OK > /CONFIG/DSHCOMPT'
        printf '%s\n' end
        printf '%s\n' 'probe semantic-command-operand'
        printf '%b\n' 'command WHICH EC\t'
        printf '%s\n' 'line ^/SYSTEM/EXEC/ECHO$'
        printf '%s\n' end
        # SED now has three options; its bare '-' is ambiguous.
        # XARGS has one option (-N), so TAB must complete the prefix.
        printf '%s\n' 'probe semantic-option'
        printf '%b\n' 'command XARGS -\t 2 ECHO < /CONFIG/DSHCOMPT'
        printf '%s\n' 'line ^SEMANTIC-OK$' end
        printf '%s\n' 'probe semantic-typed-operand'
        printf '%b\n' 'command XARGS -N 2 EC\t < /CONFIG/DSHCOMPT'
        printf '%s\n' 'line ^SEMANTIC-OK$'
        printf '%s\n' end
        printf '%s\n' 'probe semantic-file-operand'
        printf '%b\n' 'command CAT /CONFIG/DSHCOMP\t'
        printf '%s\n' 'line ^SEMANTIC-OK$'
        printf '%s\n' end
        printf '%s\n' 'probe semantic-clean'
        printf '%s\n' 'command RM /CONFIG/DSHCOMPT'
        printf '%s\n' end
    fi
    cat <<'EOF'
probe regsix-case
command CASE ABABAC IN WHEN A*B*?C DO ECHO REGSIX-CASE ESAC
line ^REGSIX-CASE$
end
probe regsix-case-quoted
command CASE 'A*' IN WHEN 'A*' DO ECHO REGSIX-QUOTED ESAC
line ^REGSIX-QUOTED$
end
probe regsix-glob
command ECHO /SYSTEM/EXEC/EC?O
line ^/SYSTEM/EXEC/ECHO$
end
probe regsix-glob-quoted
command ECHO '/SYSTEM/EXEC/EC?O'
line ^/SYSTEM/EXEC/EC[?]O$
end
probe regsix-case-class
command CASE AB IN WHEN [A-Z][!X-Z] DO ECHO REGSIX-CLASS ESAC
line ^REGSIX-CLASS$
end
probe regsix-glob-class
command ECHO /SYSTEM/EXEC/EC[H]O
line ^/SYSTEM/EXEC/ECHO$
end
probe three-stage-pipeline
command ECHO PIPE-THREE ! CAT ! CAT
line ^PIPE-THREE$
end
probe pipeline-command-prefix
command COMMAND COMMAND -V ECHO ! CAT
line ^/SYSTEM/EXEC/ECHO$
end
probe pipeline-last-success
command FALSE ! TRUE; ECHO PIPESTATUS:$?
line ^PIPESTATUS:0$
end
probe pipeline-last-failure
command TRUE ! FALSE; ECHO PIPESTATUS:$?
line ^PIPESTATUS:1$
end
probe pipeline-partial-launch
command ECHO PIPE-UNREAD ! /NOEXEC/DSHPIPEFAIL; ECHO PIPESTATUS:$?
line ^PIPESTATUS:127$
end
probe external-true
command TRUE; ECHO STATUS:$?
line ^STATUS:0$
end
probe logical-vm
command PS
line ^[0-9]+ [0-9]+ [0-9]+ [0-9]+ .*PS[ ]*$
end
probe orderly-halt
command HALT
terminal eof
end
EOF
} > "$work/probes"
set -- --dcs-port "$dcs_port"
transcript=dcs0.log
if [ "$machine" = ka10 ]; then
    set --
    transcript=simh.log
fi
"$base/../../tools/daimos-simh-harness.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot.ini" \
    --pty-run "$work/pty" --tcp-run "$work/tcp" "$@" \
    --login ROOT --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md" --boot-timeout 120 --timeout 30 || {
        cat "$work/report.md" >&2 2>/dev/null || true
        exit 1
    }
"${D6FSCK:-$PDP10_PREFIX/bin/d6fsck}" -n 4 -d "$work/media/disk" \
    > "$work/postflight.log" 2>&1
# COMM can be USER for a swapped or otherwise unreadable startup image.
# PS's parent PID identifies the actual executing shell without relying
# on COMM. WORDS is the logical user VM extent, not physical residency.
vm_words=$(tr -d '\r' < "$work/run/$transcript" | awk '
    $1 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/ && NF == 10 {
        words[$1] = $4
        if ($10 == "PS") parent = $2
    }
    END { if (parent in words) print words[parent]; else exit 1 }
')
printf 'DSH logical VM during PS: %s words (measurement, not high-water proof)\n' "$vm_words"
printf '%s\n' "$vm_words" > "$work/dsh-vm-words.txt"
echo "EDCORE $machine live v4: PASS ($compiler kernel, history $history, $memory K)"
