"""Run the complete source-extracted P-mode gun send regression suite."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"gun_target_side_send.luau").read_text(encoding="utf-8")
evidence_start=source.index("function State.GunRequiredTimingPasses(")
evidence_end=source.index("local function gunTimingCoverage(",evidence_start)
fixture=fixture.replace("-- INSERT_TIMING_EVIDENCE",source[evidence_start:evidence_end])
start=source.index("local function targetSideStudLimit(")
end=source.index("\ndo\n-- Bounded, paired blade-touch requests.",start)
test=(ROOT/"tests"/"gun_target_side_cli_primitives.luau").read_text(encoding="utf-8")
test+="\n"+fixture.replace("-- INSERT_GUN_HANDLER",source[start:end])
assert "-- INSERT_GUN_HANDLER" not in test
with tempfile.TemporaryDirectory(prefix="mm2-gun-send-") as folder:
    path=Path(folder)/"gun_send.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=60)
