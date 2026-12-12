"""Test exact 360-degree gun input and muzzle preference policies from main.lua."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"pm_offscreen_policy.luau").read_text(encoding="utf-8")
start=source.index("function State.PModeScreenOnly(")
end=source.index("local function sendGun(",start)
assert "if not inputAnchor and State.PModeNeedsGunAimAnchor()" in source
assert "State.PModePreferRealMuzzle(true,true,clear==true)" in source
assert "local verifiedMuzzle=alternateFrame and preferOffscreenPGunMuzzle(" in source
test=template.replace("-- INSERT_P_OFFSCREEN_POLICY",source[start:end])
assert "-- INSERT_" not in test
test=(ROOT/"tests"/"gun_target_side_cli_primitives.luau").read_text(encoding="utf-8")+"\n"+test
with tempfile.TemporaryDirectory(prefix="mm2-p-offscreen-") as folder:
    path=Path(folder)/"offscreen.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
