#!/bin/sh
# Append a fail-closed second-generation native bootstrap to harness probes.
# Only private guest media may be used: install replaces all five boot images.
set -eu
: "${1:?output probe file}"
timeout=${2:-43200}
case "$timeout" in ''|*[!0-9]*) exit 2;; esac
[ "$timeout" -gt 0 ]
if grep -q '^probe native-generation2-v1$' "$1"; then
    echo 'generation2 probes already present' >&2
    exit 2
fi
cat >> "$1" <<'PROBES'
# Do not ask MAKE INSTALL to revisit NATIVE: install the first generation
# directly, then compare every installed word before allowing a fresh build.
# One function: native DSH shares an eight-node budget across functions.
probe native-generation2-phase-function-v1
command DEF G1PHASES DO FOR P IN KCPP KPARSE KGEN KOPT DO IF NOT $OP BUILD/$P.DXR /OPTION/BASE/LIBEXEC/KCC/$P THEN RETURN 1 FI DONE; $OP BUILD/KCC.DXR /OPTION/BASE/EXEC/KCC DONE
end
probe native-generation2-phase-function-status-v1
command ECHO STATUS:$?
line ^STATUS:0$
end
PROBES
cat >> "$1" <<EOF
probe native-generation2-v1
command CD /OPTION/SOURCE/KCC AND SET OP INSTALL AND G1PHASES AND SET OP CMP AND G1PHASES AND MV BUILD BUILD-G1 AND MAKE NATIVE NATIVE_KCC=/OPTION/BASE/EXEC/KCC; ECHO STATUS:\$?
line ^STATUS:0$
contains !/OPTION/BASE/EXEC/KCC -S -O BUILD/DAIMOS-DRIVER.S
not_contains RECIPE FAILED
not_contains DON'T KNOW HOW TO MAKE
not_contains Internal error
timeout $timeout
end
EOF
for phase in KCC KCPP KPARSE KGEN KOPT; do
    cat >> "$1" <<EOF
probe native-generation2-compare-$phase-v1
command CD /OPTION/SOURCE/KCC AND CMP BUILD-G1/$phase.DXR BUILD/$phase.DXR; ECHO STATUS:\$?
line ^STATUS:0$
timeout 600
end
EOF
done
