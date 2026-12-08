"""Exercise the production contact direction selector in a Luau motion fixture."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("    local function spinContactDirection(record)")
end = source.index("    local function applyContact(record, targetRoot, now)", start)
fixture = (ROOT / "tests" / "fling_contact_direction.luau").read_text(encoding="utf-8")
marker = "-- INSERT_FLING_CONTACT_DIRECTION"
assert fixture.count(marker) == 1
fixture = fixture.replace(marker, source[start:end])

with tempfile.TemporaryDirectory(prefix="mm2-fling-direction-") as folder:
    test = Path(folder) / "contact_direction.luau"
    test.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(test)], check=True, timeout=60)
