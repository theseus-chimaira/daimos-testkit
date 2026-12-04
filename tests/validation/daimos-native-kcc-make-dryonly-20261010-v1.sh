#!/bin/sh
# Check boot-staged KCC make graphs without executing a native compiler build.
# Actual object compilation belongs to the separate native KCC acceptance gate.
set -eu
os_testkit=${DAIMOS_TESTKIT_REPO:-$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)}
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
: "${TMPDIR:?}"
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-make-dryonly-20261010-v1.XXXXXX")
trap 'if [ "${KEEP_WORK:-0}" = 1 ]; then echo "retained: $work"; else rm -rf "$work"; fi' EXIT HUP INT TERM

"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -o "$work/pty" \
    "$os_testkit/tools/pty-run-v1.c"
cat > "$work/probes" <<'EOF_PROBES'
probe kcc-native-default-target
command MAKE -Q -C /OPTION/SOURCE/KCC; ECHO STATUS:$?
contains STATUS:1
not_contains CANNOT PARSE
not_contains DON'T KNOW HOW TO MAKE
timeout 240
end
probe kcc-native-native-single-graph
command MAKE -Q -C /OPTION/SOURCE/KCC NATIVE; ECHO STATUS:$?
contains STATUS:1
not_contains CANNOT PARSE
not_contains DON'T KNOW HOW TO MAKE
timeout 240
end
probe kcc-native-dry-run-first-object
command MAKE -N -C /OPTION/SOURCE/KCC BUILD/CC-CPP.S; ECHO STATUS:$?
contains STATUS:0
not_contains CANNOT PARSE
not_contains DON'T KNOW HOW TO MAKE
timeout 240
end
probe kcc-native-dry-run-clean
command MAKE -N -C /OPTION/SOURCE/KCC CLEAN; ECHO STATUS:$?
contains STATUS:0
timeout 120
end
probe kcc-native-kcpp-subgraph
command MAKE -N -C /OPTION/SOURCE/KCC BUILD/KCPP1.DARC; ECHO STATUS:$?
contains STATUS:0
contains BUILD/CC-CPP.S
not_contains CANNOT PARSE
not_contains DON'T KNOW HOW TO MAKE
timeout 240
end
probe kcc-native-dry-run-first-assembly
command MAKE -N -C /OPTION/SOURCE/KCC BUILD/CCASMB.DOBJ; ECHO STATUS:$?
contains STATUS:0
contains DAS -A -F -C -O
contains BUILD/CCASMB.DOBJ BUILD/CCASMB.S
not_contains CANNOT PARSE
not_contains DON'T KNOW HOW TO MAKE
timeout 240
end
probe kcc-native-full-dry-run-expanded-link-v2
command MAKE -N -C /OPTION/SOURCE/KCC NATIVE; ECHO STATUS:$?
line ^STATUS:0$
contains DLINK --DAIMOS-UUO-RELAX -B 020 -O BUILD/KPARSE.DXR
contains DLINK --DAIMOS-UUO-RELAX -B 020 -O BUILD/KGEN.DXR
not_contains RECIPE FAILED
not_contains CANNOT PARSE
timeout 3600
end
EOF_PROBES

make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    PDP10_PREFIX="$PDP10_PREFIX" BUILD="$work/boot" \
    KCC_REPO="${KCC_REPO:-$HOME/git/kcc}" \
    DAS_REPO="${DAS_REPO:-$HOME/git/das}" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$HOME/git/daimos-tools}" \
    > "$work/build.log" 2>&1 || {
    tail -60 "$work/build.log" >&2
    exit 1
}

"$os_testkit/tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/boot.ini" \
    --pty-run "$work/pty" --login ROOT --probes "$work/probes" \
    --work-dir "$work/run" --markdown-report "$work/report.md"
echo 'daimos-native-kcc-make-dryonly-20261010-v1: PASS'
