"""Check source-extracted native gun post-hybrid obstruction and corridor gate."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
policy_start=source.index("function State.GunFinalCoverRequired(")
policy_end=source.index("-- These fractions cover the full useful body cross-section",policy_start)
start=source.index("    local point=solution.Position",source.index("local function resolveNativeGunShot("))
finish=source.index("    if State.Config.SmartNormalShot and not (",start)
fixture=(ROOT/"tests"/"native_gun_final_lane.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_GUN_FINAL_COVER_POLICY")==1
assert fixture.count("-- INSERT_NATIVE_LANE")==1
fixture=fixture.replace("-- INSERT_GUN_FINAL_COVER_POLICY",source[policy_start:policy_end])
fixture=fixture.replace("-- INSERT_NATIVE_LANE",source[start:finish])
with tempfile.TemporaryDirectory(prefix="mm2-native-gun-final-lane-") as directory:
    harness=Path(directory)/"native_gun_final_lane.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
