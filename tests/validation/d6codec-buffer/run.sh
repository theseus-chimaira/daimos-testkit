#!/bin/sh
# Historical complete-buffer codec: shared ABI, bounds, stack and parity.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
export PDP10_PREFIX=${PDP10_PREFIX:-$HOME/cross}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/d6codec-buffer.XXXXXXXX")
echo "Codec buffer evidence: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$base/.."
archive="$base/../../fixtures/retired-daimos/system/kernel/core"
crt="$validation/daimos-test-crt0.s"
stack_crt="$validation/d6codec-native-v051/crt_stack_v051.s"

# All original cases link the same three archived sources.
run_case() {
    name=$1
    start=$2
    fixture=$3
    shift 3
    "$PDP10_PREFIX/bin/p10run" --machine pdp6 --mode deposit \
        --exec-mode go --start 1000 --timeout 30 \
        --workdir "$work/$name" --name "$name" --expect __test_exit=0 \
        "$@" "$start" "$fixture" \
        "$archive/d6codec_kcore_abi.s" \
        "$archive/d6codec_encode.s" "$archive/d6codec_decode.s"
}

for name in bounds encode_bounds capacity; do
    run_case "$name" "$crt" "$base/test_$name.s"
done

# Independently recorded full DARC DXR stream and AC10..16 preservation.
python3 - "$validation/d6codec-native-v051/test_darc_v051.s" \
    "$work/test_abi.s" <<'PYGEN'
import sys
source = open(sys.argv[1]).read()
source = source.replace('d6v051_encode_literals', 'd6codec_kcore_encode_v055')
source = source.replace('d6v051_decode', 'd6codec_kcore_decode_v055')
for symbol in ('d6codec_kcore_encode_v055', 'd6codec_kcore_decode_v055'):
    needle = ' pushj 17,' + symbol + '\n'
    assert source.count(needle) == 1
    before = ''.join(' movei %d,%d\n' % (i, i + 100) for i in range(10, 17))
    after = ''.join(' caie %d,%d\n jrst fail\n' % (i, i + 100) for i in range(10, 17))
    source = source.replace(needle, before + needle + after)
open(sys.argv[2], 'w').write(source)
PYGEN
run_case abi_stack "$stack_crt" "$work/test_abi.s" --expect __v051_first_changed=016
run_case stack_fail "$stack_crt" "$base/test_stack_fail.s" --expect __v051_first_changed=016

# Preserve the independent compressed-word goldens, changing only ABI names.
for kind in configctl darc d6lz; do
    sed -e 's/d6v045_encode_literals/d6codec_kcore_encode_v055/g' \
        -e 's/d6v045_decode/d6codec_kcore_decode_v055/g' \
        "$validation/d6codec-native-v045/test_dxr_${kind}_v045.s" \
        > "$work/test_${kind}.s"
    run_case "parity-$kind" "$crt" "$work/test_${kind}.s"
done
echo 'PASS archived complete-buffer codec: 8 native runs'
