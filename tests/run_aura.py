"""Run the real, source-extracted Kill Aura and stationary Kill All state machine."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"aura.luau").read_text(encoding="utf-8")
for marker,begin,finish in [
    ("AURA","local installKillAura=function(C)","local function auraKnifeReady(record)"),
    ("CONTACT","local function auraKnifeReady(record)","installKillAura({"),
]:
    start=source.index(begin)
    end=source.index(finish,start)
    token="-- INSERT_"+marker+"\n"
    assert fixture.count(token)==1, f"Missing or repeated {marker} marker"
    fixture=fixture.replace(token,source[start:end]+"\n")
assert "-- INSERT_" not in fixture
with tempfile.TemporaryDirectory(prefix="mm2-standstill-aura-") as folder:
    path=Path(folder)/"aura.luau"
    path.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=60)
