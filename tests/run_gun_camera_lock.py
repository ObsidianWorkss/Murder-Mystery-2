"""Validate the production camera-lock controller without a game client."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"gun_camera_lock.luau").read_text(encoding="utf-8")
start=source.index("local installGunCameraLock=function(C)")
end=source.index("local cameraLockBinding=",start)
test=template.replace("-- INSERT_CAMERA_LOCK",source[start:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-camera-lock-") as folder:
    path=Path(folder)/"camera_lock.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=50)
