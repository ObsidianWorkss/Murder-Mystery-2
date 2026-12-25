"""Run the production follow-up logic against a clock of its own."""

import argparse
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("function State.FollowUp(")
logic = source[start:source.index("local function clickKnife(", start)]
wait = re.search(r"State\.GunReload=([\d.]+)", source)[1]
fixture = (ROOT / "tests" / "follow_up.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_FOLLOW_UP") == 1
with tempfile.TemporaryDirectory(prefix="mm2-follow-up-") as temporary:
    script = Path(temporary) / "follow_up.luau"
    script.write_text(fixture.replace("-- INSERT_FOLLOW_UP", logic).replace("GUN_WAIT", wait), encoding="utf-8")
    subprocess.run([args.luau, str(script)], timeout=60, check=True)
