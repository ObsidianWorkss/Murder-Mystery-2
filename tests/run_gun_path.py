"""Run current gun crossfire/bystander guard independently of other combat fixtures."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"gun_path.luau").read_text(encoding="utf-8")
start=source.index("local function sweptIntersects(",source.index("local installGunPathGuard=function(C)"))
end=source.index("    function State.CreateGunPathSnapshot()",start)
assert fixture.count("-- INSERT_SWEPT_INTERSECT")==1
fixture=fixture.replace("-- INSERT_SWEPT_INTERSECT",source[start:end])
start=source.index("    function State.GunPathClear(",end)
end=source.index("\n    end\nend\n\ninstallGunPathGuard(",start)+len("\n    end")
assert fixture.count("-- INSERT_PATH_CLEAR")==1
fixture=fixture.replace("-- INSERT_PATH_CLEAR",source[start:end])
assert "velocity.Magnitude*snapshot.Horizon" in source
assert "group.MaxSpeed*snapshot.Horizon" in source
with tempfile.TemporaryDirectory(prefix="mm2-gun-path-") as directory:
    harness=Path(directory)/"path_guard.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
