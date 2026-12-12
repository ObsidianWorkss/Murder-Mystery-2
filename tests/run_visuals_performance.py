"""Run the source-extracted visual refresh scheduling tests."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"visuals_performance.luau").read_text(encoding="utf-8")
start=source.index("function State.RefreshVisuals(periodic)")
end=source.index("\nfunction State.Destroy()",start)
assert template.count("-- INSERT_VISUAL_REFRESH")==1
test=template.replace("-- INSERT_VISUAL_REFRESH",source[start:end])
with tempfile.TemporaryDirectory(prefix="mm2-visual-perf-") as folder:
    path=Path(folder)/"visuals.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
