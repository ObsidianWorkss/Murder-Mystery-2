"""Re-execute the source's final gun snapshot/gate after hybrid refinement."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
after_cover=source.index("    if State.GunFinalCoverRequired(manual,alternateFrame)")
begin=source.index("    if not manual and State.CreateGunPathSnapshot then",after_cover)
end=source.index("    if not manual and solution then",begin)
code=source[begin:end]
assert code.count("snapshot=State.CreateGunPathSnapshot()")==1
assert "State.GunPathClear(snapshot,origin,targetFrame.Position,targetCharacter)" in code
fixture=(ROOT/"tests"/"gun_final_snapshot_refresh.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_GUN_FINAL_PATH")==1
fixture=fixture.replace("-- INSERT_GUN_FINAL_PATH",code)
with tempfile.TemporaryDirectory(prefix="mm2-final-snapshot-") as directory:
    harness=Path(directory)/"gun_final_path.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
