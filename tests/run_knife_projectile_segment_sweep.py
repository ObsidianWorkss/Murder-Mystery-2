"""Verify full blade path with bounded Spherecast chunks and queryable cover."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("local function knifeProjectilePathClear(")
end=source.index("-- When the original knife lead points into cover",begin)
fixture=(ROOT/"tests"/"knife_projectile_segment_sweep.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_PRODUCTION_KNIFE_SWEEP")==1
fixture=fixture.replace("-- INSERT_PRODUCTION_KNIFE_SWEEP",source[begin:end])
with tempfile.TemporaryDirectory(prefix="mm2-knife-sweep-chunks-") as directory:
    harness=Path(directory)/"knife_sweep_chunks.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
