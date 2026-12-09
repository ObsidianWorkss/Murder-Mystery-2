"""Test overhead and standard origins using the production candidate generator."""
import argparse
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
parser.add_argument("--output", type=Path)
parser.add_argument("--native-output", type=Path)
args = parser.parse_args()
source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("local function targetSideGunFrames(")
end = source.index("local function targetSideGunFrame(",start)
fixture = (ROOT / "tests" / "overhead_origin_candidates.luau").read_text(encoding="utf-8")
marker = "-- INSERT_OVERHEAD_CANDIDATES"
assert fixture.count(marker)==1, "Fixture marker missing"
fixture = fixture.replace(marker,source[start:end])
assert 'State.Config.GunOverheadSources=nil' in source
assert 'State.Config.KnifeOverheadSources=nil' in source
assert re.search(r'targetSideGunFrames\s*\(\s*muzzleFrame\s*,\s*torso\.Position\s*,\s*char\s*,\s*scan\.RequestedStuds\s*,\s*nil\s*,\s*true\s*,\s*true\s*,\s*true\s*\)', source), "P-mode must opt into obstructed-muzzle and close-target origins"
assert re.search(r'targetSideGunFrames\s*\(\s*muzzleFrame\s*,\s*torso\.Position\s*,\s*char\s*,\s*maxStuds\s*,\s*invis\s+and\s+invis\.Active\s*==\s*true\s*,\s*true\s*,\s*true\s*,\s*true\s*,\s*rearNeeded\s*\)', source), "M-mode must evaluate rear-side origins only when the handle ray is blocked"
assert 'option(combat, "Overhead gun origin candidates' not in source
assert 'option(knife, "Overhead knife origin candidates' not in source
if args.native_output:
    native = (ROOT / "tests" / "overhead_origin_native.luau").read_text(encoding="utf-8")
    assert native.count(marker)==1
    args.native_output.parent.mkdir(parents=True,exist_ok=True)
    args.native_output.write_text(native.replace(marker,source[start:end]),encoding="utf-8")
    print(f"Built Roblox-native dummy test: {args.native_output}")
elif args.output:
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(fixture,encoding="utf-8")
    print(f"Built overhead candidate fixture: {args.output}")
else:
    with tempfile.TemporaryDirectory(prefix="mm2-overhead-") as folder:
        test=Path(folder)/"overhead.luau"
        test.write_text(fixture,encoding="utf-8")
        subprocess.run([args.luau,str(test)],check=True,timeout=60)
