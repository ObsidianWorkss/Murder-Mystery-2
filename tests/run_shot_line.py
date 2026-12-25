"""Run the production shot-line planner against positions a moving target can reach."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("function State.ShotHypotheses(")
end = source.index("local shotBodyParts = ", start)
fixture = (ROOT / "tests" / "shot_line.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_SHOT_LINE") == 1
with tempfile.TemporaryDirectory(prefix="mm2-shot-line-") as temporary:
    script = Path(temporary) / "shot_line.luau"
    hold = source.index("function State.HoldForSureShot(")
    planner = source[start:end] + source[hold:source.index("-- A start point inside a wall", hold)]
    script.write_text(fixture.replace("-- INSERT_SHOT_LINE", planner), encoding="utf-8")
    subprocess.run([args.luau, str(script)], timeout=60, check=True)
