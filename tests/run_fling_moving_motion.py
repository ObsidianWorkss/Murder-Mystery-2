"""Run the production fling motion observer against deterministic networked movement."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("    local function observeMotion(record, root, now)")
end = source.index("    local function recover(record, now, message, delay, reason)", start)
fixture = (ROOT / "tests" / "fling_moving_motion.luau").read_text(encoding="utf-8")
fixture = fixture.replace("-- INSERT_MOVING_MOTION_OBSERVER", source[start:end])
start = source.index("    local function sweepLead(")
end = source.index("    local function dropBelow(", start)
fixture = fixture.replace("-- INSERT_SWEEP_LEAD", source[start:end])
assert "-- INSERT_" not in fixture
with tempfile.TemporaryDirectory(prefix="mm2-fling-motion-") as temporary:
    script = Path(temporary) / "moving_motion.luau"
    script.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(script)], timeout=60, check=True)
