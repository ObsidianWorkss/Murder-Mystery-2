"""Generate the exact production hybrid solver in a safe Roblox-native dummy fixture."""

import argparse
from pathlib import Path

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--native-output",type=Path,required=True)
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"hybrid_gun_native.luau").read_text(encoding="utf-8")
begin=source.index("local function sampleRayHitsBody(")
end=source.index("-- A moving opponent's edge timing hypotheses",begin)
assert fixture.count("-- INSERT_HYBRID_SAMPLE_RAY")==1
fixture=fixture.replace("-- INSERT_HYBRID_SAMPLE_RAY",source[begin:end])
begin=source.index("local hybridGunRings=")
end=source.index("-- Only P removes the screen constraint",begin)
assert fixture.count("-- INSERT_HYBRID_ENGINE")==1
fixture=fixture.replace("-- INSERT_HYBRID_ENGINE",source[begin:end])
assert "FireServer" not in fixture
args.native_output.parent.mkdir(parents=True,exist_ok=True)
args.native_output.write_text(fixture,encoding="utf-8")
print(f"Generated source-extracted hybrid native fixture: {args.native_output}")
