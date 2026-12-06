"""Check both protected overlays reject a correctly checksummed overlap."""
from pathlib import Path
import subprocess
import sys
packer, bundle_dir, pre_dir = map(Path, sys.argv[1:4])
for index in (0, 4):
    result = subprocess.run([sys.executable, str(packer),
        "--max-user-words", "15360", "--live-tail", f"{index}:500",
        "--verify-bundle", str(bundle_dir/"overlays/DOVL01"),
        "--resident-map", str(pre_dir/"resident-pre-v1.map"),
        "--resident-image", str(pre_dir/"resident-pre-v1.dxr"),
        "--final-map", str(bundle_dir/"das-overlay-v6.map"),
        "--final-image", str(bundle_dir/"das-overlay-v6.dxr")],
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if result.returncode == 0 or "invalid bundle extent or checksum" not in result.stdout:
        raise SystemExit(f"overlay {index}: unexpected result\n"+result.stdout)
    print(f"PASS: live tail overlap for overlay {index} rejected")
