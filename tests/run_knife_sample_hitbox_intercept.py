"""Production knife flight-time solver against size-aware edge and turn cases."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("local function solveIntercept(")
end=source.index("local function selectMotionVelocity(",begin)
fixture=(ROOT/"tests"/"knife_sample_hitbox_intercept.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_PRODUCTION_KNIFE_SAMPLE_INTERCEPT")==1
fixture=fixture.replace("-- INSERT_PRODUCTION_KNIFE_SAMPLE_INTERCEPT",source[begin:end])
assert "point,sampleLead=State.KnifeSampleIntercept(positionAt,worldOffset," in source
assert "bodyQuery.FilterDescendantsInstances = {part}" in source
assert "sampleRayHitsBody(origin-(point-sample),sample,bodyQuery,part)" in source
with tempfile.TemporaryDirectory(prefix="mm2-knife-body-sample-") as directory:
    harness=Path(directory)/"knife_body_sample.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
