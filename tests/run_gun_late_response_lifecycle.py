"""Guard correlated gun replies against weapon cleanup and respawn races."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"gun_late_response_lifecycle.luau").read_text(encoding="utf-8")
begin=source.index('local weaponServiceScript = RS.ClientServices:FindFirstChild("WeaponService")')
end=source.index('-- Recent server-reported ray feedback',begin)
test=fixture.replace("-- INSERT_GUN_RESPONSE",source[begin:end])
assert "-- INSERT_GUN_RESPONSE" not in test
with tempfile.TemporaryDirectory(prefix="mm2-gun-reply-") as folder:
    path=Path(folder)/"gun_reply.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
