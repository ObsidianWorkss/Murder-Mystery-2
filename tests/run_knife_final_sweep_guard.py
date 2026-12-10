"""Source-extract the final real-handle blade-width gate and its predicate."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
policy_start=source.index("local function knifeFinalSweepRequired(")
policy_end=source.index("function State.GetKnifeFullBodySnapshot()",policy_start)
guard_start=source.index("            if knifeFinalSweepRequired(solution,usingAlternate) then")
guard_end=source.index("            if usingAlternate and (handle.Position-selectedAt)",guard_start)
fixture=(ROOT/"tests"/"knife_final_sweep_guard.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_FINAL_SWEEP_POLICY")==1
assert fixture.count("-- INSERT_KNIFE_FINAL_SWEEP_GUARD")==1
fixture=fixture.replace("-- INSERT_KNIFE_FINAL_SWEEP_POLICY",source[policy_start:policy_end])
fixture=fixture.replace("-- INSERT_KNIFE_FINAL_SWEEP_GUARD",source[guard_start:guard_end])
with tempfile.TemporaryDirectory(prefix="mm2-final-swept-knife-") as directory:
    harness=Path(directory)/"knife_sweep.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
