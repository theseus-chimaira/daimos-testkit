#!/bin/sh
# Reuse the DCS acceptance harness with a forced disk-history cache miss:
# sixteen long commands cannot coexist in the 512-word history cache.
set -eu
export TMPDIR=${TMPDIR:-$HOME/tmp}
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/dsh-history-live-v5.XXXXXX")
echo "History live probes: $work"
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
fill_a=$(printf '%055d' 0 | tr 0 A)
fill_b=$(printf '%055d' 0 | tr 0 B)
fill_c=$(printf '%048d' 0 | tr 0 C)
{
    i=0
    while [ "$i" -lt 16 ]; do
        tag=$(printf 'HC%02d-' "$i")
        printf 'probe long-history-%02d\ncommand ECHO %s%s %s %s\n' \
            "$i" "$tag" "$fill_c" "$fill_a" "$fill_b"
        printf 'line ^%s%s %s %s$\nend\n' \
            "$tag" "$fill_c" "$fill_a" "$fill_b"
        i=$((i + 1))
    done
    printf 'probe evicted-history-recall\ncommand '
    i=0
    while [ "$i" -lt 16 ]; do
        printf '\020'
        i=$((i + 1))
    done
    printf '\nline ^HC00-%s %s %s$\nend\n' "$fill_c" "$fill_a" "$fill_b"
} > "$work/probes-v5"
export EDCORE_EXTRA_PROBES="$work/probes-v5"
exec "$base/daimos-edcore-dsh-live-20261206-v4.sh" "$@"
