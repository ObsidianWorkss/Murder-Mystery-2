"""Exercise the shipped P-mode real-muzzle fallback decision in isolation."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("    local targetFrame,targetName,solution,aimError=selectAim()")
end = source.index("    -- Recalculate once if the muzzle moved materially", start)
fixture = (ROOT / "tests" / "gun_muzzle_preference.luau").read_text(encoding="utf-8")
marker = "-- INSERT_PREFER_MUZZLE"
assert fixture.count(marker) == 1
harness = fixture.replace(marker, source[start:end])

with tempfile.TemporaryDirectory(prefix="mm2-gun-muzzle-") as folder:
    path = Path(folder) / "gun_muzzle.luau"
    path.write_text(harness, encoding="utf-8")
    subprocess.run([args.luau, str(path)], check=True, timeout=60)
