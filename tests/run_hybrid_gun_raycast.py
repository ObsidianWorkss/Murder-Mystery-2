"""Test the current production hybrid gun solver with deterministic body geometry doubles."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"hybrid_gun_raycast.luau").read_text(encoding="utf-8")
begin=source.index("local function sampleRayHitsBody(")
end=source.index("-- A moving opponent's edge timing hypotheses",begin)
assert fixture.count("-- INSERT_HYBRID_SAMPLE_RAY")==1
fixture=fixture.replace("-- INSERT_HYBRID_SAMPLE_RAY",source[begin:end])
begin=source.index("local hybridGunRings=")
end=source.index("-- Only P removes the screen constraint",begin)
assert fixture.count("-- INSERT_HYBRID_ENGINE")==1
fixture=fixture.replace("-- INSERT_HYBRID_ENGINE",source[begin:end])
assert "FireServer" not in fixture
with tempfile.TemporaryDirectory(prefix="mm2-hybrid-ray-") as directory:
    harness=Path(directory)/"hybrid_gun.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
