#!/bin/sh
# Build the host component and install into the selected PDP-10 prefix.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
export PDP10_PREFIX
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
mkdir -p "$TMPDIR" "$PDP10_PREFIX/bin"
: "${JOBS:=2}"
case "$JOBS" in ''|*[!0-9]*|0) echo "invalid JOBS" >&2; exit 2;; esac
# This repository contains tests/documentation, not a host executable.
# Install an immutable tracked source snapshot; run tests from checkout.
cd "$root"
mkdir -p "$PDP10_PREFIX/share"
name="daimos-testkit"
dest=$(mktemp -d "$PDP10_PREFIX/share/$name-v1.XXXXXXXX")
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
(dest / "SOURCE-COMMIT-v1.txt").write_bytes(
    subprocess.check_output(["git", "-C", str(root), "rev-parse", "HEAD"]))
PYDATA
alias="$PDP10_PREFIX/share/$name"
if [ -e "$alias" ] && [ ! -L "$alias" ]; then
    echo "refusing to replace non-symlink $alias" >&2; exit 1
fi
python3 - "$alias" "$dest" <<'PYDATA'
import os, sys, tempfile
from pathlib import Path
alias, dest = map(Path, sys.argv[1:])
with tempfile.TemporaryDirectory(prefix=".snapshot-alias-v1.", dir=alias.parent) as tmp:
    link = Path(tmp) / "link"
    link.symlink_to(dest.name)
    os.replace(link, alias)
PYDATA
printf 'Installed tracked source snapshot: %s\n' "$dest"
