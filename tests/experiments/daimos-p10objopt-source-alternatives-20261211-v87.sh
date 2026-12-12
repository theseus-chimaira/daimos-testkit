#!/bin/sh
# Reuse the V291 admission fixture; only the direct increment/JRST
# positive is supported by this experimental source generator.
set -eu
: "${P10SUPER:?}" "${P10OBJOPT:?}" "${V87_GENERATOR:?}" "${V87_WORK:?}"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
sh "$base/daimos-p10super-pair-policy-20261210-v291.sh" > "$V87_WORK/policy-fixture.log"
fixture=$(sed -n 's/^V291 evidence: //p' "$V87_WORK/policy-fixture.log")
printf 'domain\tobject\tsource\nfixture\t%s/probe.dobj\t%s/probe.s\n' "$fixture" "$fixture" > "$V87_WORK/fixture-binding.tsv"
python3 "$V87_GENERATOR" "$P10OBJOPT" "$V87_WORK/fixture-binding.tsv" "$V87_WORK/fixture-generated"
python3 - "$V87_WORK/fixture-generated/alternatives.tsv" <<'PY'
import csv,sys,pathlib
rows=list(csv.DictReader(open(sys.argv[1]),delimiter='\t'))
assert len(rows)==1 and rows[0]['offset']=='000000',rows
assert pathlib.Path(rows[0]['candidate']).is_file()
print('V87 one supported positive; rejected V291 sites not generated PASS')
PY
