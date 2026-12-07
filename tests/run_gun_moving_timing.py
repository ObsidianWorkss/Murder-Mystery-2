"""Test the actual conservative gun timing selector and ray coverage function."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
parser.add_argument("--output",type=Path)
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
start=source.index("function State.GunRequiredTimingPasses(root,onScreenOnly)")
end=source.index("function State.GunTimingShifts(",start)
production=source[start:end]
assert 'State.GunRequiredTimingPasses(root,onScreenOnly)' in source
assert 'local requiredTimingPasses=State.GunRequiredTimingPasses(timingRoot,onScreenOnly)' in source
assert 'kind=="Gun" and State.GunRequiredTimingPasses(root,onScreenOnly)' in source
test=(ROOT/"tests"/"gun_moving_timing.luau").read_text(encoding="utf-8")
marker="-- INSERT_GUN_MOVING_TIMING"
assert test.count(marker)==1
test=test.replace(marker,production)
if args.output:
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(test,encoding="utf-8")
else:
    with tempfile.TemporaryDirectory(prefix="mm2-moving-gun-") as tmp:
        path=Path(tmp)/"gun_timing.luau"
        path.write_text(test,encoding="utf-8")
        subprocess.run([args.luau,str(path)],check=True,timeout=60)
