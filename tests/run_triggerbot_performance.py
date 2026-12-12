"""Validate adaptive gun scanning using the production triggerbot state machine."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"triggerbot.luau").read_text(encoding="utf-8")
start=source.index("local installTriggerbot=function(C)")
end=source.index("installTriggerbot({",start)
template=template.replace("-- INSERT_TRIGGERBOT",source[start:end])
start=source.index("local installEmergencyStop = function(C)")
end=source.index("installEmergencyStop({",start)
template=template.replace("-- INSERT_EMERGENCY",source[start:end])
assert "-- INSERT_" not in template
with tempfile.TemporaryDirectory(prefix="mm2-trigger-perf-") as folder:
    path=Path(folder)/"triggerbot.luau"
    path.write_text(template,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=60)
