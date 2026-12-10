"""Source-extract conservative timing and verify exact target-part proof."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
sample_start=source.index("local function sampleRayHitsBody(")
sample_end=source.index("-- A moving opponent's edge timing hypotheses",sample_start)
timing_start=source.index("local function gunTimingCoverage(")
timing_end=source.index("function State.GunTimingShifts(",timing_start)
fixture=(ROOT/"tests"/"gun_timing_exact_body.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_SAMPLE_RAY")==1
assert fixture.count("-- INSERT_TIMING_COVERAGE")==1
fixture=fixture.replace("-- INSERT_SAMPLE_RAY",source[sample_start:sample_end])
fixture=fixture.replace("-- INSERT_TIMING_COVERAGE",source[timing_start:timing_end])
assert "gunTimingCoverage(origin, point, timingShifts, bodyQuery," in source
assert "State.GunRequiredTimingPasses(root,onScreenOnly) or nil,part)" in source
assert "gunTimingCoverage(origin,point,shifts,params,required,part)" in source
with tempfile.TemporaryDirectory(prefix="mm2-exact-timing-") as directory:
    harness=Path(directory)/"timing_part.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
