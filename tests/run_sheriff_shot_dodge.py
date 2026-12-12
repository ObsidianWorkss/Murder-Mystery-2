"""Exercise the production sheriff dodge lane evaluator and controller."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"sheriff_shot_dodge.luau").read_text(encoding="utf-8")
start=source.index("local function evaluateGunDangerLane(")
end=source.index("\nlocal params=RaycastParams.new()",start)
lane_end=source.index("local installSheriffShotDodge=function(C)",start)
test=template.replace("-- INSERT_SHERIFF_LANE_POLICY",source[start:lane_end])
test=test.replace("-- INSERT_SHERIFF_DODGE",source[lane_end:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-sheriff-dodge-") as folder:
    path=Path(folder)/"sheriff_dodge.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=45)
