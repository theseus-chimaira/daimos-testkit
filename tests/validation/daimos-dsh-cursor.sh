#!/bin/sh
# The separate cursor probes reuse the redirect witness builder.
set -eu
base=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
exec sh "$base/daimos-dsh-redir.sh" cursor
