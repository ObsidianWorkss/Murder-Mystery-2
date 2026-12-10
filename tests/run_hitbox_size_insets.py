"""Test true per-axis collision size margins shared by gun and knife solvers."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("function State.InteriorHitboxHalf(")
end=source.index("-- A moving opponent's edge timing hypotheses",begin)
fixture=(ROOT/"tests"/"hitbox_size_insets.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_PRODUCTION_HITBOX_INTERIOR")==1
fixture=fixture.replace("-- INSERT_PRODUCTION_HITBOX_INTERIOR",source[begin:end])
assert 'local half=State.InteriorHitboxHalf(part.Size,.06)' in source
assert 'local half=State.InteriorHitboxHalf(part.Size,.07)' in source
with tempfile.TemporaryDirectory(prefix="mm2-hitbox-interior-") as directory:
    harness=Path(directory)/"size_inset.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
