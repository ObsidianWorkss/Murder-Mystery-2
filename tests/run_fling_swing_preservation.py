"""Extract and test production fling-start weapon cleanup using pure Luau."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
parser.add_argument("--output",type=Path)
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
start=source.index("local function stopWeaponActionsForFling(")
end=source.index("installPlayerFling({State = State",start)
test=(ROOT/"tests"/"fling_swing_preservation.luau").read_text(encoding="utf-8")
marker="-- INSERT_STOP_WEAPON_ACTIONS_FOR_FLING"
assert test.count(marker)==1
test=test.replace(marker,source[start:end])
if args.output:
    args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(test,encoding="utf-8")
else:
    with tempfile.TemporaryDirectory(prefix="mm2-fling-swing-") as temporary:
        script=Path(temporary)/"swing_preservation.luau"
        script.write_text(test,encoding="utf-8")
        subprocess.run([args.luau,str(script)],check=True,timeout=60)
