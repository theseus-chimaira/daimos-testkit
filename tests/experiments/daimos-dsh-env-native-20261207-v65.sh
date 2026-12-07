#!/bin/sh
set -eu
: "${DAIMOS_REPO:?}" "${PDP10_PREFIX:?}" "${DSH_GCC:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp} PATH="$PDP10_PREFIX/bin:$PATH"
w=$(mktemp -d "$TMPDIR/dsh-env-native-v65.XXXXXX")
echo "Env native evidence: $w"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
incs="-I$DAIMOS_REPO/userland/dsh -I$DAIMOS_REPO/userland/libc -I$PDP10_PREFIX/include"
for dir in boot core drivers fs mm modules proc storage; do
    incs="$incs -I$DAIMOS_REPO/system/kernel/$dir"
done
"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 $incs -S "$base/daimos-dsh-env-native-20261207-v65.c" -o "$w/test.s"
das -F -C -O "$w/env.dobj" "$base/daimos-dsh-env-pdp6-20261207-v65.s"
p10run --machine pdp6 --emulator simh --mode deposit --exec-mode go --timeout 120 --workdir "$w/simh" --name dsh_env_v65 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/test.s" "$base/daimos-dsh-env-pdp6-20261207-v65.s" "$base/daimos-dsh-run-append-pdp6-20261207-v65.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/simh.log" 2>&1 || { tail -35 "$w/simh.log"; exit 1; }
echo "Env native SIMH PASS"

"$DSH_GCC" -std=gnu99 -Os -march=pdp6 -mcpu=pdp6 -DDSH_ENV_CURATED $incs -S "$base/daimos-dsh-env-native-20261207-v65.c" -o "$w/test-curated.s"
p10run --machine pdp6 --emulator aap --mode deposit --exec-mode step --step-limit 30000000 --timeout 120 --workdir "$w/aap" --name dsh_env_curated_v65 --expect __test_exit=0 "$base/../validation/daimos-test-crt0-v1.s" "$w/test-curated.s" "$base/daimos-dsh-env-pdp6-20261207-v65.s" "$base/daimos-dsh-run-append-pdp6-20261207-v65.s" "$DAIMOS_REPO/userland/dsh/dsh_s6_pdp6_v20.s" > "$w/aap.log" 2>&1 || { tail -35 "$w/aap.log"; exit 1; }
echo "Env native curated AAP PASS"
