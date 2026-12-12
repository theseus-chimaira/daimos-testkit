#!/bin/sh
# V48 focused source-slice and backing tests using existing native runner.
set -eu
: "${PDP10_PREFIX:?}" "${V48_REFERENCE_DIR:?}" "${V48_CANDIDATE_DIR:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
validation="$self/../validation"
work=$(mktemp -d "$TMPDIR/p10super-suffix-test-v48.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
for v in reference candidate; do
    case "$v" in
        reference) file=$V48_REFERENCE_DIR/file_runtime.s; backing=$V48_REFERENCE_DIR/fs_backing.s;;
        candidate) file=$V48_CANDIDATE_DIR/file_runtime-v48.s; backing=$V48_CANDIDATE_DIR/fs_backing-v48.s;;
    esac
    {
        printf '.text\n.globl file_dup2_share_v142\n.globl file_readchar_result\n'
        sed -n '/^file_dup2_share_v142:$/,/^file_dup2_replace:$/p' "$file" | sed '$d'
        # Include the preceding unsupported-device error tail and all read exits.
        sed -n '/^file_readchar_error_v48:$/,/^file_readchar_ttydpy:$/p' "$file" | sed '$d'
        sed -n '/^file_readchar_result:$/,/^; int file_writechar/p' "$file" | sed '$d'
        sed -n '/^file_cursor_unlock_v142:$/,/^; AC1 descriptor; ordinary close/p' "$file" | sed '$d'
    } > "$work/file-$v.s"
    for cpu in pdp6 ka10; do
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
            --start 1000 --step-limit 200000 --timeout 20 --workdir "$work/file-$v-$cpu" \
            --name "file-suffix-v48-$v-$cpu" --expect __test_exit=0 \
            "$validation/daimos-test-crt0-v1.s" "$work/file-$v.s" "$self/daimos-p10super-suffix-20261211-v48-file.s"
        "$PDP10_PREFIX/bin/p10run" --machine "$cpu" --mode deposit --exec-mode step \
            --start 1000 --step-limit 200000 --timeout 20 --workdir "$work/backing-$v-$cpu" \
            --name "root-backing-v48-$v-$cpu" --expect __test_exit=0 \
            "$validation/daimos-test-crt0-v1.s" "$backing" "$V48_REFERENCE_DIR/ret.s" "$self/daimos-p10super-suffix-20261211-v48-backing.s"
    done
done
