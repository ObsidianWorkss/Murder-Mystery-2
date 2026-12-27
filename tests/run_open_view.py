"""Who counts as in plain view: hats, coins, other players, crates and walls."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
parser.add_argument("--source",default=str(ROOT/"main.lua"))
args=parser.parse_args()
source=Path(args.source).read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"open_view.luau").read_text(encoding="utf-8")
def cut(first,last):
    start=source.index(first)
    return source[start:source.index(last,start)]
for marker,code in (("-- INSERT_PATH",cut("local function segmentHitsBox(","-- Local-only geometry probe for the gun")),
        ("-- INSERT_THROW_TARGET",cut("function State.ThrowContact(","function State.FireTrickshot("))):
    assert fixture.count(marker+"\n")==1
    fixture=fixture.replace(marker+"\n",code+"\n")
with tempfile.TemporaryDirectory(prefix="mm2-open-view-") as directory:
    harness=Path(directory)/"open_view.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
