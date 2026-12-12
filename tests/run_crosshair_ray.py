"""Check current production crosshair and virtual hitbox acquisition."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"crosshair_ray.luau").read_text(encoding="utf-8")
begin=source.index("local crosshairRayParams=RaycastParams.new()")
end=source.index("-- Automatic weapon assistance only uses visible on-screen targets.",begin)
test=template.replace("-- INSERT_CROSSHAIR",source[begin:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-crosshair-") as folder:
    path=Path(folder)/"crosshair.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
