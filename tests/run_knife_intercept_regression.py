"""Run the current intercept implementation against compact deterministic cases."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
start=source.index("local function solveIntercept(")
end=source.index("local function refineKnifeIntercept(",start)
test=(ROOT/"tests"/"knife_intercept_regression.luau").read_text(encoding="utf-8")
test=test.replace("-- INSERT_KNIFE_INTERCEPT_SOLVER",source[start:end])
with tempfile.TemporaryDirectory(prefix="mm2-knife-intercept-") as temp:
    script=Path(temp)/"intercept.luau"
    script.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(script)],check=True,timeout=60)
