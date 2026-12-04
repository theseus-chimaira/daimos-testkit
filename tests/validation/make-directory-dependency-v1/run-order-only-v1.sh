#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${MAKE_ORDER_CANDIDATE_V1:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DAIMOS_HARNESS_FAIL_FAST=1
here=$(CDPATH= cd -- "$(dirname "$0")" && pwd -P)
repo=$(CDPATH= cd -- "$here/../../.." && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-make-order-only-v1.XXXXXX")
echo "$work"
trap 'echo "Evidence: $work"' EXIT
for name in order-only-v1 reproducer-v1; do
    s6text --encode "$here/$name.mk" "$work/$name.s6"
done
python3 - "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$work/prepare-v1.py" <<'PY'
import sys
from pathlib import Path
s=Path(sys.argv[1]).read_text()
s=s.replace("run(args)\nrun(['d6fsck'", """# Use only the private candidate MAKE, never the active guest.
make = Path(os.environ['MAKE_ORDER_CANDIDATE_V1']).resolve()
for i, arg in enumerate(args):
    if arg.startswith('/SYSTEM/EXEC/MAKE:'):
        args[i] = '/SYSTEM/EXEC/MAKE:' + str(make / 'userland/make.block.dxr') + ':555:dxr'
    elif arg.startswith('/OPTION/SOURCE/KCC/DAIMOS.MK:'):
        args[i] = '/OPTION/SOURCE/KCC/DAIMOS.MK:' + str(make / 'staged-v1/DAIMOS.MK') + ':644:binwords'
args += ['-f', '/CONFIG/MORDER1:' + str(work / 'order-only-v1.s6') + ':644:binwords',
         '-f', '/CONFIG/MDIRV1:' + str(work / 'reproducer-v1.s6') + ':644:binwords']
run(args)
run(['d6fsck'""",1)
Path(sys.argv[2]).write_text(s)
PY
DCS_PORT=${DCS_PORT:-33165} GE_PORT=${GE_PORT:-47165} python3 "$work/prepare-v1.py" "$KCC_ORIGINAL_BUILD" "$KCC_ASSIGNMENT_CANDIDATE_V1/resume-fixtures-v1" "$work" "$KCC_RESUME_RUNTIME" "$KCC_ASSIGNMENT_CANDIDATE_V1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
cp "$here/order-only-v1.probes" "$work/probes"
cat >> "$work/probes" <<'EOF'
probe kcc-cd
command CD /OPTION/SOURCE/KCC; ECHO STATUS:$?
line ^STATUS:0$
end
probe kcc-restore-retained
command TOUCH BUILD/CCDATA-CPP.S AND TOUCH BUILD/CCDATA-CPP.DOBJ; ECHO STATUS:$?
line ^STATUS:0$
end
probe kcc-full-dry-run
command MAKE -N NATIVE; ECHO STATUS:$?
line ^STATUS:0$
not_contains MAKE: BUILD BUILD/CCDATA-CPP.S
not_contains MAKE: BUILD BUILD/CCDATA-CPP.DOBJ
contains DLINK --DAIMOS-UUO-RELAX -B 020 -O BUILD/KPARSE.DXR
contains DLINK --DAIMOS-UUO-RELAX -B 020 -O BUILD/KGEN.DXR
timeout 3600
end
EOF
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
