"""Run the production fall check around a fling, from start to every ending."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
fixture = (ROOT / "tests" / "fling_void.luau").read_text(encoding="utf-8")
for marker, first, last in (
    ("-- INSERT_FALL_CHECK", "    local fallCheck\n", "    local saved, returning\n"),
    ("-- INSERT_STOP", "    function State.StopFling(message)\n", "    function State.SetFlingMode(mode)\n"),
):
    assert fixture.count(marker) == 1 and source.count(first) == 1
    start = source.index(first)
    fixture = fixture.replace(marker, source[start:source.index(last, start)])
start = source.index("        fling.Active, fling.Target = true, target.UserId\n")
assert "pauseFallCheck()" in source[start:start + 140], "a fling must switch the fall check off as it starts"

with tempfile.TemporaryDirectory(prefix="mm2-fling-void-") as folder:
    test = Path(folder) / "fling_void.luau"
    test.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(test)], check=True, timeout=60)
