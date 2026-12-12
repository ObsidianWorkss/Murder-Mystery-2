"""Run queued round-archive tests, including cancellation on hot reload."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"behavior_export.luau").read_text(encoding="utf-8")
start=source.index("local function resumeBehaviorExport(job)")
end=source.index("\nlocal function behaviorText(",start)
test=template.replace("-- INSERT_ROUND_EXPORTER",source[start:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-behavior-export-") as folder:
    path=Path(folder)/"export.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=45)
