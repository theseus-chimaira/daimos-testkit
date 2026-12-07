#!/bin/sh
# The v1697 global-PI model is historical. V39 preserves its pin/refusal
# witnesses and tests the actual PI6-only lock, including disk continuity.
# Retain the old entry point for callers of the historical test target.
set -eu
self=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
exec "$self/daimos-k01-mm-free-pi6-20261207-v39.sh" "$@"
