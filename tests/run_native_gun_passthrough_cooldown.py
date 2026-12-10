"""Check production native gun pass-through accounting without a live remote."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("    local function intercepted(remote,...)")
end=source.index("    local closure=type(newcclosure)",begin)
fixture=(ROOT/"tests"/"native_gun_passthrough_cooldown.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_NATIVE_PASSTHROUGH_WRAPPER")==1
fixture=fixture.replace("-- INSERT_NATIVE_PASSTHROUGH_WRAPPER",source[begin:end])
with tempfile.TemporaryDirectory(prefix="mm2-native-cooldown-") as directory:
    harness=Path(directory)/"native_gun_cooldown.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
