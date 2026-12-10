"""Verify production knife final-body ray logic with deterministic geometry."""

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
body_start=source.index("local function knifeFinalBodyEvidence(")
body_end=source.index("function State.GetKnifeFullBodySnapshot()",body_start)
fixture=(ROOT/"tests"/"knife_final_body_evidence.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_SAMPLE_RAY")==1
assert fixture.count("-- INSERT_KNIFE_FINAL_BODY")==1
fixture=fixture.replace("-- INSERT_KNIFE_SAMPLE_RAY",source[sample_start:sample_end])
fixture=fixture.replace("-- INSERT_KNIFE_FINAL_BODY",source[body_start:body_end])
assert 'not knifeFinalBodyEvidence(' in source[source.index("local function startThrow("):source.index("local function clickKnife(")]
with tempfile.TemporaryDirectory(prefix="mm2-knife-final-body-") as directory:
    harness=Path(directory)/"knife_final_body.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
