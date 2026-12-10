"""Source-extract the knife viewport conversion used by target ranking."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("local function knifeAimCursor(")
end=source.index("local function chooseTarget(",begin)
fixture=(ROOT/"tests"/"knife_viewport_cursor.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_VIEWPORT_CURSOR")==1
fixture=fixture.replace("-- INSERT_KNIFE_VIEWPORT_CURSOR",source[begin:end])
assert "cursor=knifeAimCursor(camera,focusX,focusY)" in source
with tempfile.TemporaryDirectory(prefix="mm2-knife-viewport-") as directory:
    harness=Path(directory)/"knife_cursor.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
