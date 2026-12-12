"""Run production aim/juke learning persistence checks without the unrelated combat suite."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
test=(ROOT/"tests"/"rl_learning.luau").read_text(encoding="utf-8")

def section(begin: str, end: str) -> str:
    start=source.index(begin)
    return source[start:source.index(end,start)]

for marker, begin, end in [
    ("PHASE_GUARD","function State.IsCombatOrSpectating()","\ninstallSettings({"),
    ("SPACE_DURATION","local function styleSpaceDuration(","local function styleSpinAngle("),
    ("IMPORT_RL_ROWS","local function importRLRows(","if type(isfile)"),
    ("RL_POLICY","local function styleRLContext(","local learningFile="),
    ("SAVE_POLICY","State.LearningStorage={","function State.GetAimLearningSnapshot("),
    ("GUN_LATENCY","function State.RecordGunResponseLatency(","function State.GunPredictionLead("),
    ("GUN_LEAD","function State.GunPredictionLead(","function State.GunMuzzleFollowsRig("),
    ("AIM_RECORDER","function State.GetAimLearningSnapshot(","function State.AimNetworkDelay("),
]:
    test=test.replace("-- INSERT_"+marker,section(begin,end))
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-rl-learning-") as folder:
    path=Path(folder)/"learning.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=55)
