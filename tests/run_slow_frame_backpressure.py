"""Exercise the production slow-frame backpressure policy in standalone Luau."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"slow_frame_backpressure.luau").read_text(encoding="utf-8")
start=source.index("function State.ShouldDeferSlowFrameWork(")
end=source.index("local function timedBackground(",start)
assert 'if pingElapsed >= 3 then' in source
ping_begin=source.index('if pingElapsed >= 3 then',end)
ping_end=source.index('if elapsed < 0.2 then return end',ping_begin)
assert '\n        return\n' in source[ping_begin:ping_end]
assert 'if savedMs>=8 then' in source
assert 'if State.ShouldDeferSlowFrameWork(dt,os.clock()) then' in source
test=fixture.replace("-- INSERT_SLOW_FRAME_BACKPRESSURE",source[start:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-slow-frame-") as folder:
    path=Path(folder)/"backpressure.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
