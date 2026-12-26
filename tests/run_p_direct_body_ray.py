"""Test source-extracted P-mode direct current-body ray with no live shots."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
parser.add_argument("--native-output", type=Path)
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
fixture = (ROOT / "tests" / ("p_direct_body_native.luau" if args.native_output else "p_direct_body_ray.luau")).read_text(encoding="utf-8")
sections = {
    "P_BODY_ELIGIBLE": ("function State.GunTargetBodyEligible(char,part,ghost)", "local function hiddenBodyPart(part)"),
    "P_BODY_RAYCAST": ("local function sampleRayHitsBody(", "-- A moving opponent's edge timing hypotheses"),
    "P_TIMING_EVIDENCE": ("function State.GunTimingEvidenceValid(explicitClick,solution,required)", "local function gunTimingCoverage("),
    "P_CURRENT_BODY_RAY": ("    local function currentBodyRay(char,origin,pathSnapshot)", "    -- Smart Normal is deliberately manual; triggerbot must instead evaluate"),
}
assert 'local explicitClick=not requestedTrigger and preferred==nil and strict~=true' in source
assert 'State.GunTimingEvidenceValid(explicitClick,solution,requiredTimingPasses)' in source
for marker, (start, end) in sections.items():
    token = "-- INSERT_" + marker
    assert fixture.count(token) == 1
    a = source.index(start)
    fixture = fixture.replace(token, source[a:source.index(end, a)])

if args.native_output:
    args.native_output.parent.mkdir(parents=True, exist_ok=True)
    args.native_output.write_text(fixture, encoding="utf-8")
    print(f"Built Roblox-native isolated P body test: {args.native_output}")
    raise SystemExit(0)

with tempfile.TemporaryDirectory(prefix="mm2-p-body-") as folder:
    harness = Path(folder) / "p_body.luau"
    harness.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
