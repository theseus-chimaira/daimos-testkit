#!/bin/sh
# Exercise the exact candidate setters with the existing native test harness.
set -eu
: "${PDP10_PREFIX:?}" "${DSH_EXEC_SOURCE:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
w=$(mktemp -d "$TMPDIR/dsh-job-fields-v337.XXXXXX")
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
python3 - "$DSH_EXEC_SOURCE" "$w/test.c" <<'PY'
from pathlib import Path
import re,sys
s=Path(sys.argv[1]).read_text()
defines=re.findall(r'^#define DSH_JOB_(?:STATUS|STATE|TTY)_(?:MASK|SHIFT)\s+.*$',s,re.M)
assert len(defines)==5
parts=[]
for name in ('state','status','tty'):
    m=re.search(r'^static void\ndsh_job_set_'+name+r'\(.*?\n\}',s,re.M|re.S)
    assert m
    parts.append(m[0])
Path(sys.argv[2]).write_text('typedef unsigned long kword_t;\nstruct dsh_job_progress {kword_t a,b,c,meta,tail;};\n'+'\n'.join(defines+parts)+r'''
static const kword_t patterns[] = {
    0UL,0777777777777UL,0400000000000UL,0252525252525UL,0525252525252UL
};
int main(void)
{
    struct dsh_job_progress j;
    unsigned int i,n;
    kword_t old,v;
    for(i=0;i<5;++i) {
        old=patterns[i];
        for(n=0;n<512;++n) {
            v=n;
            if(n&1U) v|=0400000000000UL;
            j.a=0123456701234UL; j.tail=0765432107654UL;
            j.meta=old;
            dsh_job_set_state(&j,v);
            if(j.meta!=((old&~(03UL<<8))|((v&03UL)<<8))) return 1;
            j.meta=old;
            dsh_job_set_status(&j,v);
            if(j.meta!=((old&~0377UL)|(v&0377UL))) return 2;
            j.meta=old;
            dsh_job_set_tty(&j,v);
            if(j.meta!=((old&~(017UL<<10))|((v&017UL)<<10))) return 3;
            if(j.a!=0123456701234UL || j.tail!=0765432107654UL) return 4;
        }
    }
    return 0;
}
''')
PY
printf '.bss\n.globl __test_exit\n__test_exit: .block 1\n' > "$w/exit.s"
for mode in gcc-Os gcc-O2 kcc; do
    case "$mode" in
      gcc-*) pdp10-dec-none-gcc -std=gnu99 -"${mode#gcc-}" -march=pdp6 -mcpu=pdp6 -DDSH_NATIVE_RUN_V202 -S "$w/test.c" -o "$w/test-$mode.s";;
      kcc) kcc -Pgnu99 -O -x=pdp6 -m=gas -DDSH_NATIVE_RUN_V202 -S "$w/test.c" -o "$w/test-$mode.s";;
    esac
    for emu in simh aap; do
        p10run --machine pdp6 --emulator "$emu" --mode deposit --exec-mode step \
            --step-limit 2000000 --timeout 60 --workdir "$w/$mode-$emu" \
            --name job_fields_v337 --expect __test_exit=0 \
            "$base/../validation/daimos-test-crt0-v1.s" "$w/exit.s" "$w/test-$mode.s" \
            > "$w/$mode-$emu.log" 2>&1 || { tail -30 "$w/$mode-$emu.log"; exit 1; }
        echo "$mode $emu 7680 field updates PASS"
    done
done
echo "Evidence $w"
