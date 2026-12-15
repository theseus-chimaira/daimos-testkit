#!/bin/sh
# Reproducible native-host launcher for the PDP-6 multi-member suite.
# Relay binaries from an earlier host architecture must not be reused.
set -eu
: "${DAIMOS_REPO:?}"
: "${PDP10_PREFIX:?}"
export TMPDIR=${TMPDIR:-$HOME/tmp}
script_dir=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
testkit_root=$(CDPATH= cd -- "$script_dir/../../.." && pwd)
work=$(mktemp -d "$TMPDIR/daimos-multimember.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

${HOST_CC:-cc} -std=c99 -O2 -Wall -Wextra -o "$work/pty-run" \
    "$testkit_root/tools/pty-run.c"
${HOST_CC:-cc} -std=c99 -O2 -Wall -Wextra -o "$work/tcp-run" \
    "$testkit_root/tools/tcp-run.c"
export PTY_RUN="$work/pty-run"
export TCP_RUN="$work/tcp-run"

sh "$script_dir/run-multimember.sh"
echo 'daimos-d6fs-hdd-multimember: PASS'
