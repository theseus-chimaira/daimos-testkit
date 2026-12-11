#!/bin/sh
# Test production PI entry/return with real nested software interrupts.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-pi-stack-regression-v1.XXXXXX")
trap 'echo "Evidence: $work"' EXIT
src=$DAIMOS_REPO/system/kernel/core/kcore_pi_pdp6.s
python3 - "$src" "$self/test-native-v1.s" "$work" <<'PY'
from pathlib import Path
import sys
src, test, work = map(Path, sys.argv[1:])
s = src.read_text()
t = test.read_text()
# Interrupt exactly after selecting the kernel base but before changing
# the ownership bitmap; also after restoring logical ownership but before
# restoring the interrupted SP. Only PI6 receives the injected PI5.
a = '        move 17,mach_kernel_sp\n        movei 1,0101\n'
b = '        xorm 1,mach_stack_state_v1\n        move 17,pdp10_pi_sp_save(2)\n'
assert s.count(a) == s.count(b) == 1
s = s.replace(a, '        move 17,mach_kernel_sp\n        cono 0004,04004\n        movei 1,0101\n')
s = s.replace(b, '        xorm 1,mach_stack_state_v1\n        cain 2,012\n        cono 0004,04004\n        move 17,pdp10_pi_sp_save(2)\n')
(work/'nested-window-v1.s').write_text(s)
# The physical PI6 return must not inject the logical-window probe.
s = s.replace('        cain 2,012\n        cono 0004,04004\n', '        cain 2,012\n        jrst inject_return_v1\n        jrst inject_done_v1\ninject_return_v1:\n        move 1,mach_stack_state_v1\n        trne 1,1\n        cono 0004,04004\ninject_done_v1:\n')
(work/'nested-window-v1.s').write_text(s)
(work/'test-nested-v1.s').write_text(t.replace('expected_nested_v1:\n        .word 0', 'expected_nested_v1:\n        .word 2'))
PY
# The actual pre-fix prologue is the negative control. Supply only the
# otherwise undefined state symbol, not a simulated implementation.
git -C "${DAIMOS_HISTORY_REPO:-$DAIMOS_REPO}" show eeb62a99d455769476f8cc82d4bc774c2e0a337a:system/kernel/core/kcore_pi_pdp6.s > "$work/baseline-v1.s"
printf '\n.bss\n.globl mach_stack_state_v1\nmach_stack_state_v1: .block 1\n' >> "$work/baseline-v1.s"
run() {
    cpu=$1 name=$2 test=$3 pi=$4
    "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit \
        --exec-mode go --start 1000 --timeout 20 \
        --workdir "$work/$cpu-$name" --name "pi-stack-$name-v1" \
        --expect __test_exit=0 "$self/../daimos-test-crt0-v1.s" \
        "$test" "$pi" > "$work/$cpu-$name.log" 2>&1
}
for cpu in pdp6 ka10; do
    run "$cpu" production "$self/test-native-v1.s" "$src" || { cat "$work/$cpu-production.log"; exit 1; }
    run "$cpu" nested "$work/test-nested-v1.s" "$work/nested-window-v1.s" || { cat "$work/$cpu-nested.log"; exit 1; }
    if run "$cpu" baseline "$self/test-native-v1.s" "$work/baseline-v1.s"; then
        echo "FAIL: old PI entry accepted on $cpu"; exit 1
    fi
    grep -q '^FAIL: __test_exit:' "$work/$cpu-baseline.log" || { cat "$work/$cpu-baseline.log"; exit 1; }
    echo "PASS: $cpu production, nested transition windows, baseline rejected"
done
