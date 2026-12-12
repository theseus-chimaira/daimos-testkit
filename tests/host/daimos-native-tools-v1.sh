#!/bin/sh
set -eu
: "${DAIMOS_REPO:?set DAIMOS_REPO}"
TMPDIR=${TMPDIR:-$HOME/tmp}
export TMPDIR
exec python3 "$(dirname "$0")/native-tools-host-v1.py"
