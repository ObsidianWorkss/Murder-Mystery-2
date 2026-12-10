"""Exercise production limb target policy without Roblox character side effects."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = (ROOT / "main.lua").read_text(encoding="utf-8")
begin = source.index("local function gunPartAimPriority(kind,name,profile,allowKnifePartial)")
finish = source.index("local function aimPartUtility(", begin)
fixture = (ROOT / "tests" / "knife_partial_body_priority.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_PART_PRIORITY") == 1
fixture = fixture.replace("-- INSERT_KNIFE_PART_PRIORITY", source[begin:finish])
with tempfile.TemporaryDirectory(prefix="mm2-m-partial-") as directory:
    harness = Path(directory) / "partial_body.luau"
    harness.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
