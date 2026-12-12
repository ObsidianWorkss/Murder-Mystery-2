"""Execute source-extracted callback timing tracer regression checks."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"lag_trace.luau").read_text(encoding="utf-8")
begin=source.index("function State.StartLagTrace(seconds)")
end=source.index("\ndo\n    function State.FixCamera()",begin)
test=template.replace("-- INSERT_FRAME_MONITOR",source[begin:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-lag-trace-") as folder:
    path=Path(folder)/"trace.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
