"""Test the production assisted-gun final cover-margin gating policy."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("function State.GunFinalCoverRequired(")
end=source.index("-- These fractions cover the full useful body cross-section",begin)
fixture=(ROOT/"tests"/"gun_final_corridor_policy.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_GUN_FINAL_CORRIDOR_POLICY")==1
fixture=fixture.replace("-- INSERT_GUN_FINAL_CORRIDOR_POLICY",source[begin:end])
assert 'if State.GunFinalCoverRequired(manual,alternateFrame)' in source
with tempfile.TemporaryDirectory(prefix="mm2-final-gun-cover-") as directory:
    harness=Path(directory)/"gun_cover.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
