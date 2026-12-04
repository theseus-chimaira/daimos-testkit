#!/bin/sh
# Isolate the native CCPP.C self-bootstrap failure on private 256K media.
# Keep the normal MAKE recipe and the individual phase tests separate.
# Standalone phase streams are retained on the root disk for inspection.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-native-kcc-ccpp-diagnostic-v1.XXXXXX")
trap 'printf "Artifacts retained: %s\n" "$work"' EXIT
timeout=${KCC_CCPP_TIMEOUT_V1:-1800}
case "$timeout" in ''|*[!0-9]*) exit 2;; esac
[ "$timeout" -gt 0 ]
bootstrap=${KCC_BOOT_BUILD:-$PDP10_PREFIX/lib/kcc/bootstrap}
kcc_repo=${KCC_REPO:-$HOME/git/kcc}
git -C "$DAIMOS_REPO" rev-parse HEAD > "$work/daimos.rev"
git -C "$DAIMOS_REPO" diff > "$work/daimos.diff"
git -C "$kcc_repo" rev-parse HEAD > "$work/kcc.rev"
git -C "$kcc_repo" diff > "$work/kcc.diff"
sha256sum "$bootstrap"/*.dxr > "$work/bootstrap.sha256"

# Each probe reports its own status. A failed earlier phase invalidates
# downstream results, but the harness still captures available artifacts.
cat > "$work/probes" <<EOF
probe ccpp-make-v1
command MAKE -C /OPTION/SOURCE/KCC BUILD/CCPP.S; ECHO STATUS:\$?
line ^STATUS:0$
not_contains RECIPE FAILED
timeout $timeout
end
probe ccpp-scratch-after-make-v1
command LS /SCRATCH
timeout 60
end
probe ccpp-source-directory-v1
command CD /OPTION/SOURCE/KCC; ECHO STATUS:\$?
line ^STATUS:0$
end
probe ccpp-kpt-scratch-v1
command KCC -KPT -R=/SCRATCH/CCPP-V1.KPT -X=PDP6 -PGNU99 -M=GAS -DHOST_DAIMOS=1 -DHOST_UNIX=0 -I/OPTION/SOURCE/KCC/SELF/INCLUDE -I/OPTION/SOURCE/KCC/ABI CCPP.C; ECHO STATUS:\$?
line ^STATUS:0$
timeout $timeout
end
probe ccpp-kpt-scratch-stat-v1
command STAT /SCRATCH/CCPP-V1.KPT; ECHO STATUS:\$?
line ^STATUS:0$
timeout 60
end
probe ccpp-kpt-disk-v1
command KCC -KPT -R=/CONFIG/CCPP-V1.KPT -X=PDP6 -PGNU99 -M=GAS -DHOST_DAIMOS=1 -DHOST_UNIX=0 -I/OPTION/SOURCE/KCC/SELF/INCLUDE -I/OPTION/SOURCE/KCC/ABI CCPP.C; ECHO STATUS:\$?
line ^STATUS:0$
timeout $timeout
end
probe ccpp-kpt-identity-v1
command CMP /SCRATCH/CCPP-V1.KPT /CONFIG/CCPP-V1.KPT; ECHO STATUS:\$?
line ^STATUS:0$
timeout $timeout
end
probe ccpp-kpt-disk-stat-v1
command STAT /CONFIG/CCPP-V1.KPT; ECHO STATUS:\$?
line ^STATUS:0$
end
probe ccpp-parse-v1
command /OPTION/BASE/LIBEXEC/KCC/KPARSE -T=PDP6 -M=GAS -PGNU99 -R=/CONFIG/CCPP-V1.KIR /CONFIG/CCPP-V1.KPT; ECHO STATUS:\$?
line ^STATUS:0$
timeout $timeout
end
probe ccpp-kir-stat-v1
command STAT /CONFIG/CCPP-V1.KIR; ECHO STATUS:\$?
line ^STATUS:0$
end
probe ccpp-gen-v1
command /OPTION/BASE/LIBEXEC/KCC/KGEN -R=/CONFIG/CCPP-V1.KP2 /CONFIG/CCPP-V1.KIR; ECHO STATUS:\$?
line ^STATUS:0$
timeout $timeout
end
probe ccpp-kp2-stat-v1
command STAT /CONFIG/CCPP-V1.KP2; ECHO STATUS:\$?
line ^STATUS:0$
end
probe ccpp-opt-v1
command /OPTION/BASE/LIBEXEC/KCC/KOPT -R=/CONFIG/CCPP-V1.S /CONFIG/CCPP-V1.KP2; ECHO STATUS:\$?
line ^STATUS:0$
timeout $timeout
end
probe ccpp-assembly-stat-v1
command STAT /CONFIG/CCPP-V1.S; ECHO STATUS:\$?
line ^STATUS:0$
end
probe ccpp-assembly-identity-v1
command CMP BUILD/CCPP.S /CONFIG/CCPP-V1.S; ECHO STATUS:\$?
line ^STATUS:0$
timeout $timeout
end
EOF
# Check the native interactive command length before starting SIMH.
awk '/^command / && length(substr($0,9)) > 180 { print; bad=1 }
     END { exit bad+0 }' "$work/probes"

"${HOST_CC:-cc}" -std=c99 -O2 -Wall -Wextra -Werror \
    -o "$work/pty" "$repo/tools/pty-run-v1.c"
make -C "$DAIMOS_REPO/system/boot/pdp6" image \
    BUILD="$work/boot" BOOT_PROFILE=full ROOT=disk \
    BOOT_CORE_WORDS=01000000 SIMH_CPU_KWORDS=256 \
    KCC_BOOT_BUILD="$bootstrap" KCC_REPO="$kcc_repo" \
    DAS_REPO="${DAS_REPO:-$HOME/git/das}" \
    DAIMOS_TOOLS_REPO="${DAIMOS_TOOLS_REPO:-$HOME/git/daimos-tools}" \
    > "$work/build.log" 2>&1 || { tail -60 "$work/build.log"; exit 1; }
sh "$repo/tests/lib/daimos-simh-headless.sh" "$work/boot/boot.ini" \
    "$work/boot/headless-v1.ini" "${DCS_PORT:-32989}" "${GE_PORT:-46989}"
grep -q '^set cpu 256k$' "$work/boot/headless-v1.ini"
for i in 0 1 2 3; do
    grep -q "^attach -q dsk$i " "$work/boot/headless-v1.ini"
    grep -q "^attach -q dr$i " "$work/boot/headless-v1.ini"
done
"$repo/tools/daimos-simh-harness-v4.sh" \
    --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/headless-v1.ini" \
    --pty-run "$work/pty" --login ROOT --boot-timeout 120 \
    --probes "$work/probes" --work-dir "$work/run" \
    --markdown-report "$work/report.md"
echo 'daimos-native-kcc-ccpp-diagnostic-v1: PASS'
