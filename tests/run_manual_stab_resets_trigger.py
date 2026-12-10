"""Confirm production manual stabs reset old auto-contact ownership flags."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("local function stabKnife(record, preferred)")
end=source.index("local function knifeFeedback(message)",begin)
fixture=(ROOT/"tests"/"manual_stab_resets_trigger.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_PRODUCTION_MANUAL_STAB")==1
fixture=fixture.replace("-- INSERT_PRODUCTION_MANUAL_STAB",source[begin:end])
with tempfile.TemporaryDirectory(prefix="mm2-stab-marker-") as directory:
    harness=Path(directory)/"manual_stab.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
