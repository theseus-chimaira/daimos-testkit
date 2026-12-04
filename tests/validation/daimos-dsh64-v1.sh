#!/bin/sh
# Private full256 PDP-6 guest using the candidate DSH and DSHCOMP only.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_TEST_BUILD_V1:?}" "${KCC_ORIGINAL_BUILD:?}" "${KCC_RESUME_RUNTIME:?}" "${KCC_RESUME_BOOT_V1:?}" "${KCC_ASSIGNMENT_CANDIDATE_V1:?}" "${KCC_RECOVERED_FIXTURES:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PATH="$PDP10_PREFIX/bin:$PATH"
export DSH_TEST_BUILD_V1 KCC_RESUME_BOOT_V1 DAIMOS_HARNESS_FAIL_FAST=1
repo=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd -P)
work=$(mktemp -d "$TMPDIR/daimos-dsh64-live-v1.XXXXXX")
echo "$work"
trap 'echo "Evidence: $work"' EXIT
DCS_PORT=${DCS_PORT:-33197} GE_PORT=${GE_PORT:-47197} python3 "$repo/tests/validation/daimos-native-kcc-resume-assignment-v1.py" "$KCC_ORIGINAL_BUILD" "$KCC_RECOVERED_FIXTURES" "$work" "$KCC_RESUME_RUNTIME" "$KCC_ASSIGNMENT_CANDIDATE_V1" > "$work/prepare.log" 2>&1 || { tail -12 "$work/prepare.log"; exit 1; }
python3 - "$work/probes" <<'PY'
import sys
from pathlib import Path
v='0123456789ABCDEF'*4
n='N'*64
literal='A'*31+'$?'+ 'B'*30+'*'
assert len(v)==len(n)==len(literal)==64
p='/SCRATCH/ABCDEFGHIJKLMNOPQRSTUVWX/ABCDEFGHIJKLMNOPQRSTUVWX/ABCDE'
assert len(p)==64
with Path(sys.argv[1]).open('w') as f:
    def probe(name, cmd, lines=(), status=None, forbidden=()):
        assert len(cmd)<=180, cmd
        if status is not None:
            cmd+='; ECHO STATUS:$?'
            lines=tuple(lines)+('STATUS:'+str(status),)
        f.write('probe '+name+'\ncommand '+cmd+'\n'+''.join('line ^'+__import__('re').escape(l)+'$\n' for l in lines)+''.join('not_contains '+l+'\n' for l in forbidden)+'timeout 120\nend\n')
    probe('64-unquoted','ECHO '+v,(v,),0)
    probe('64-single-quoted',"ECHO '"+literal+"'",(literal,),0)
    probe('65-rejected','ECHO '+v+'X',('DSH: SYNTAX',))
    probe('65-rejected-status','ECHO STATUS:$?',('STATUS:2',))
    probe('64-value','SET LONG '+v,status=0)
    probe('64-variable','ECHO $LONG',(v,),0)
    probe('64-name','SET '+n+' Z',status=0)
    probe('64-name-enumeration','SET',(n+'=Z','LONG='+v),0)
    probe('64-name-unset','UNSET '+n,status=0)
    probe('64-name-removed','SET',('LONG='+v,),0,(n+'=Z',))
    probe('64-export','EXPORT LONG',status=0)
    probe('64-child','DSH -C \'ECHO $LONG\'',(v,),0)
    probe('64-substitution','ECHO $(ECHO $LONG)',(v,),0)
    probe('64-parent-one','MKDIR '+p.rsplit('/',2)[0],status=0)
    probe('64-parent-two','MKDIR '+p.rsplit('/',1)[0],status=0)
    probe('64-path-create','TOUCH '+p,status=0)
    probe('64-path-stat','STAT '+p,status=0)
    probe('64-glob','ECHO '+p[:-1]+'?',(p,),0)
    probe('64-quoted-glob',"ECHO '"+p[:-1]+"?'",(p[:-1]+'?',),0)
    probe('64-double-quoted','ECHO "$LONG"',(v,),0)
    probe('64-alias',"ALIAS 'V=ECHO "+v[:57]+"'",status=0)
    probe('64-alias-execution','V',(v[:57],),0)
    probe('64-remove','RM '+p,status=0)
    probe('ordinary-external','TRUE',status=0)
PY
sh "$repo/tools/daimos-simh-harness-v4.sh" --daimos-repo "$DAIMOS_REPO" --dofile "$work/boot/resume-assignment-v1.ini" --pty-run "$KCC_ORIGINAL_BUILD/pty" --login ROOT --boot-timeout 120 --probes "$work/probes" --work-dir "$work/run" --markdown-report "$work/report.md"
