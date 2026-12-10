"""Verify actual fresh per-part knife prediction and release integration."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("function State.KnifeBodyPartMotion(")
end=source.index("local function tryFullBodyKnifeRaycast(",begin)
fixture=(ROOT/"tests"/"knife_part_motion_snapshot.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_PART_MOTION")==1
fixture=fixture.replace("-- INSERT_KNIFE_PART_MOTION",source[begin:end])
body=source[source.index("local function tryFullBodyKnifeRaycast("):
    source.index("function State.GetKnifeFullBodySnapshot()")]
assert "local motion=State.KnifeBodyPartMotion(part,root,origin,item,frame)" in body
assert "State.KnifeSampleIntercept(motion.PositionAt,delta," in body
assert "solution.KnifePredictionOrigin=bestMotion.Anchor" in body
assert "solution.KnifePredictionSpeed=bestMotion.Speed" in body
assert "solution.KnifePredictionDelay=bestMotion.Delay" in body
assert "if candidates>=maxCandidates or os.clock()-started>=maxSeconds then return end" in body
throw=source[source.index("local function startThrow("):
    source.index("local function clickKnife(")]
assert throw.count("State.MModeScreenOnly(strict),record.Item)")>=2
with tempfile.TemporaryDirectory(prefix="mm2-knife-fresh-part-") as directory:
    harness=Path(directory)/"knife_part_motion.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
