"""Test which start point a magic throw picks, and that walls around it are respected."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
primitives=(ROOT/"tests"/"gun_target_side_cli_primitives.luau").read_text(encoding="utf-8")
primitives+="\nlocal RaycastParams,OverlapParams={new=function() return {} end},{new=function() return {} end}\n"
for name,token,begin in (
    ("knife_target_side_wall","-- INSERT_KNIFE_WALL_CHECK","local function knifeProjectilePathClear("),
    ("knife_target_side_selection","-- INSERT_KNIFE_ORIGIN_CHOOSER","local function targetSideKnifeThrow("),
):
    test=primitives+"\n"+(ROOT/"tests"/(name+".luau")).read_text(encoding="utf-8")
    assert test.count(token)==1
    start=source.index(begin)
    test=test.replace(token,source[start:source.index("\nend\n",start)+5])
    with tempfile.TemporaryDirectory(prefix="mm2-knife-side-") as folder:
        path=Path(folder)/(name+".luau")
        path.write_text(test,encoding="utf-8")
        subprocess.run([args.luau,str(path)],check=True,timeout=60)
