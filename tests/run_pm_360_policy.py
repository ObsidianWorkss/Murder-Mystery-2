"""Test the production P/M screen policy without changing normal weapon modes."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()

source=(ROOT/"main.lua").read_text(encoding="utf-8")
start=source.index("function State.PModeScreenOnly(requested)")
end=source.index("local function sendGun(",start)
code=source[start:end]
assert 'onScreenOnly=State.PModeScreenOnly(onScreenOnly)' in source
assert source.count("State.MModeScreenOnly(strict)")>=2
assert 'State.MModeScreenOnly(false)' in source
fixture=(ROOT/"tests"/"pm_360_policy.luau").read_text(encoding="utf-8")
fixture=fixture.replace("-- INSERT_PM_SCREEN_POLICY",code)
with tempfile.TemporaryDirectory(prefix="mm2-pm-screen-") as temporary:
    test=Path(temporary)/"pm_360_policy.luau"
    test.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(test)],check=True,timeout=60)
