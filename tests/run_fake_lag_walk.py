"""Run the exact production fake-walk lifecycle controller in a mocked R15 rig."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"fake_lag_walk.luau").read_text(encoding="utf-8")
start=source.index("do\n-- Fake lag walk:")
end=source.index("\ndo\n-- Equipped emotes",start)
test=template.replace("-- INSERT_FAKE_LAG_WALK",source[start:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-fake-walk-") as folder:
    path=Path(folder)/"fake_walk.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=50)
