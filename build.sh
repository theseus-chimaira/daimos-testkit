#!/bin/sh
# Build the host component and install into the selected PDP-10 prefix.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
case "$PDP10_PREFIX" in /*) ;; *) PDP10_PREFIX="$PWD/$PDP10_PREFIX" ;; esac
export PDP10_PREFIX
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
mkdir -p "$TMPDIR"
. "$root/install-priv-v1.sh"
: "${JOBS:=2}"
case "$JOBS" in ''|*[!0-9]*|0) echo "invalid JOBS" >&2; exit 2;; esac
# This repository contains tests/documentation, not a host executable.
# Install an immutable tracked source snapshot; run tests from checkout.
cd "$root"
name="daimos-testkit"
dest=$(mktemp -d "$TMPDIR/$name-v1.XXXXXXXX")
python3 - "$root" "$dest" <<'PYDATA'
import os, shutil, subprocess, sys
from pathlib import Path
root, dest = map(Path, sys.argv[1:])
files = subprocess.check_output(["git", "-C", str(root), "ls-files", "-z"])
for raw in files.split(b"\0"):
    if not raw:
        continue
    rel = Path(os.fsdecode(raw))
    src, out = root / rel, dest / rel
    if not src.is_file() and not src.is_symlink():
        raise SystemExit("missing tracked input: " + str(src))
    out.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, out, follow_symlinks=False)
# Include this build entry point even before its initial commit.
shutil.copy2(root / "build.sh", dest / "build.sh")
shutil.copy2(root / "install-priv-v1.sh", dest / "install-priv-v1.sh")
(dest / "SOURCE-COMMIT-v1.txt").write_bytes(
    subprocess.check_output(["git", "-C", str(root), "rev-parse", "HEAD"]))
PYDATA
p10_install_snapshot "$dest" "$name"
rm -rf "$dest"
