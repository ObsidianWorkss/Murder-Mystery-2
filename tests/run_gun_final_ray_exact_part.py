"""Verify exact body-part identity at both gun dispatch gates."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("local function sampleRayHitsBody(")
end=source.index("-- A moving opponent's edge timing hypotheses",begin)
assert 'sampleRayHitsBody(origin-(targetFrame.Position-body),body,params,part)' in source
assert 'sampleRayHitsBody(originFrame.Position-(point-body),body,bodyParams,finalPart)' in source
fixture=(ROOT/"tests"/"gun_final_ray_exact_part.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_GUN_RAY_SAMPLE")==1
fixture=fixture.replace("-- INSERT_GUN_RAY_SAMPLE",source[begin:end])
with tempfile.TemporaryDirectory(prefix="mm2-exact-body-ray-") as directory:
    harness=Path(directory)/"exact_body.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
