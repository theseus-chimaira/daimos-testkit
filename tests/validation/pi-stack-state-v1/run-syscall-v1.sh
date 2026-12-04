#!/bin/sh
# Force real PI6 between monitor-mode entry and stack switch, and between
# restoring the logical user stack and JRST 2. Source-link real routines.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/daimos-pi-syscall-regression-v1.XXXXXX")
trap 'echo "Evidence: $work"' EXIT
pi=$DAIMOS_REPO/system/kernel/core/kcore_pi_pdp6.s
sys=$DAIMOS_REPO/system/kernel/proc/mach_user_pdp6.s
python3 - "$sys" "$self/syscall-native-v1.s" "$work" <<'PY'
from pathlib import Path
import sys
src,test,work=map(Path,sys.argv[1:])
s=src.read_text()
a='        hrrz 1,000040\n'
b='        move 17,mach_user_sp\n        jrst 2,@mach_syscall_save\n'
assert s.count(a)==s.count(b)==1
s=s.replace(a,a+'        cono 0004,04002\n').replace(b,'        move 17,mach_user_sp\n        cono 0004,04002\n        jrst 2,@mach_syscall_save\n')
(work/'syscall-window-v1.s').write_text(s)
(work/'test-window-v1.s').write_text(test.read_text().replace('expected_ticks_v1: .word 0','expected_ticks_v1: .word 3'))
PY
for cpu in pdp6 ka10; do
    for profile in production windows; do
        test=$self/syscall-native-v1.s; source=$sys
        if [ "$profile" = windows ]; then
            test=$work/test-window-v1.s; source=$work/syscall-window-v1.s
        fi
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit \
            --exec-mode go --start 1000 --timeout 20 \
            --workdir "$work/$cpu-$profile" --name "pi-syscall-$profile-v1" \
            --expect __test_exit=0 "$self/../daimos-test-crt0-v1.s" \
            "$test" "$pi" "$source" > "$work/$cpu-$profile.log" 2>&1 || {
            cat "$work/$cpu-$profile.log"; exit 1;
        }
        echo "PASS: $cpu monitor entry/return $profile"
    done
done
