#!/bin/sh
# Validate extraction against the independently qualified historical SAV.
set -eu
: "${TMPDIR:=$HOME/tmp}"
mkdir -p "$TMPDIR"
work=$(mktemp -d "$TMPDIR/tendmp.XXXXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
case "$1" in /*) tool=$1;; *) tool=$PWD/$1;; esac
case "$2" in /*) tape=$2;; *) tape=$PWD/$2;; esac
case "$3" in /*) expected=$3;; *) expected=$PWD/$3;; esac
cd "$work"
"$tool" -t "$tape" > listing
grep -q 'DBKAC  SAV' listing
"$tool" -x "$tape"
cmp dbkac.sav "$expected"
echo 'PASS: historical DECtape directory and DBKAC extraction'
