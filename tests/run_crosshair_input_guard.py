"""Source-extract the production crosshair selector's early input guards."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("local selectCrosshairGunTarget=function(C)")
end=source.index("-- Automatic weapon assistance only uses visible on-screen targets.",begin)
fixture=(ROOT/"tests"/"crosshair_input_guard.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_CROSSHAIR_INPUT_SELECTOR")==1
fixture=fixture.replace("-- INSERT_CROSSHAIR_INPUT_SELECTOR",source[begin:end])
with tempfile.TemporaryDirectory(prefix="mm2-crosshair-input-") as directory:
    harness=Path(directory)/"crosshair.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
