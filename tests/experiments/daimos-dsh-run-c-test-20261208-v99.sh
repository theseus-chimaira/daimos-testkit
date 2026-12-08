#!/bin/sh
# V98 vs V99 actual C RUN encoders; compare every partial capacity.
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
mkdir -p "$TMPDIR"
w=$(mktemp -d "$TMPDIR/dsh-run-c-test-v99.XXXXXX")
echo "RUN C evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$w" "$base" <<'PY'
from pathlib import Path
import sys
w,base=map(Path,sys.argv[1:]);a='/* Append a plain counted record.';z='static int\ndsh_launch_path('
def extract(v):
    s=(base/('daimos-dsh-executor-20261208-v%d.c'%v)).read_text()
    return s[s.index(a):s.index(z)]
old,new=extract(98),extract(99)
ref=old.replace('dsh_run_env_bound_v89','ref_run_env_bound_v89')
for n in ('append_record','append_path','append_env_record','build_run'):
    ref=ref.replace('dsh_'+n,'ref_'+n)
(w/'run-builders-v65.inc').write_text(ref+'\n'+new)
(w/'old.inc').write_text(old)
(w/'new.inc').write_text(new)
# Same inputs, checks and output capacities in each independent timing run.
s=(base/'daimos-dsh-run-native-20261207-v65.c').read_text();a=s.index('static int check(');z=s.index('\nint main',a)
s=s[:a]+'''static int check(unsigned int argc,int expected)
{
        unsigned int i, cap;
        int a;
        a=dsh_build_run(0,0,&state,&path,argc,argv,7,8,SYS_RUN_PGRP_NEW,0);
        if(expected && a!=expected)return 1;
        if(a<0)return 0;
        for(cap=0;cap<=(unsigned int)a;++cap) {
                for(i=0;i<194U;++i)result[i]=012345670123UL;
                if(dsh_build_run(result+1U,cap,&state,&path,argc,argv,7,8,SYS_RUN_PGRP_NEW,0)!=a)return 2;
                if(result[0]!=012345670123UL)return 3;
                for(i=cap+1U;i<194U;++i)if(result[i]!=012345670123UL)return 4;
        }
        return 0;
}
'''+s[z:]
(w/'speed.c').write_text(s)
PY
incs="-I$w -I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for d in boot core drivers fs mm modules proc storage; do incs="$incs -I$DAIMOS_REPO/system/kernel/$d"; done
for cc in gcc kcc; do
    if [ "$cc" = gcc ]; then c="$DSH_GCC"; flags='-std=gnu99 -Os -march=pdp6 -mcpu=pdp6'; else c=kcc; flags='-Pgnu99 -O -x=pdp6 -m=gas'; fi
    "$c" $flags $incs -S "$base/daimos-dsh-run-native-20261207-v65.c" -o "$w/$cc-test.s"
    p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/$cc-simh" --name run_c_v99 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$cc-test.s" "$DAIMOS_REPO/userland/libc/s6_join-v1.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$cc.log" 2>&1 || { tail -30 "$w/$cc.log"; exit 1; }
    echo "$cc differential PASS"
done
for v in old new; do
    cp "$w/$v.inc" "$w/run-builders-v65.inc"
    "$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$w/speed.c" -o "$w/$v-speed.s"
    p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 30000000 --timeout 120 --workdir "$w/$v-aap" --name run_c_v99 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/$v-speed.s" "$DAIMOS_REPO/userland/libc/s6_join-v1.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/$v.log" 2>&1 || { tail -30 "$w/$v.log"; exit 1; }
    printf '%s ' "$v"; grep '^P10RUN_STOP_V1' "$w/$v-aap/run_c_v99.report.txt"
done
