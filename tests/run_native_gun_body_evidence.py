"""Test production native redirect's final body evidence before sending."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("    local finalPart=solution.AimPart")
end=source.index("    if State.Config.ConservativeGun and (solution.TimingPassed or 0)<5 then",begin)
fixture=(ROOT/"tests"/"native_gun_body_evidence.luau").read_text(encoding="utf-8")
margin_start=source.index("local function hybridGunBodyMargin(")
margin_end=source.index("local function tryHybridGunRaycast(",margin_start)
assert fixture.count("-- INSERT_PRODUCTION_GUN_BODY_MARGIN")==1
fixture=fixture.replace("-- INSERT_PRODUCTION_GUN_BODY_MARGIN",source[margin_start:margin_end])
assert fixture.count("-- INSERT_NATIVE_GUN_BODY_GATE")==1
fixture=fixture.replace("-- INSERT_NATIVE_GUN_BODY_GATE",source[begin:end])
assert 'remote:FireServer' not in fixture
with tempfile.TemporaryDirectory(prefix="mm2-native-body-") as directory:
    harness=Path(directory)/"native_body.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
