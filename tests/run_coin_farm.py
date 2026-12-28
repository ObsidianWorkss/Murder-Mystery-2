"""Run the production coin autofarm in a small world with coins."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("local installCoinFarm=function(C)")
end = source.index("local gameplay=RS:FindFirstChild(", start)
fixture = (ROOT / "tests" / "coin_farm.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_FARM") == 1
with tempfile.TemporaryDirectory(prefix="mm2-coin-farm-") as temporary:
    script = Path(temporary) / "coin_farm.luau"
    script.write_text(fixture.replace("-- INSERT_FARM", source[start:end]), encoding="utf-8")
    subprocess.run([args.luau, str(script)], timeout=100, check=True)
